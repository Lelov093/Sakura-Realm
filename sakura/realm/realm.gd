extends Node3D

# Eye, aim, vertical FOV, featured hour, flying
const SHOTS=[
	[Vector3(6.,0.,105.),Vector3(6,24.,0),41.5,10.15,false],
	[Vector3(-5.,0.,10.),Vector3(5,21,1.),88.,15.45,false],
	[Vector3(14.,1.36,26.),Vector3(32,7,-24.),51.,16.55,true],
	[Vector3(30.,.63,132.),Vector3(23.,25.,0.),41.,17.51,true],
	[Vector3(-21.,0.,111.),Vector3(-11.,30.,0.),48.,22.,false],
	[Vector3(11.,-5.74,-168.),Vector3(2.,-1.,0.),49.,6.35,true]
]
# J moves through close views without advancing the sun.
const DETAILS=[
	[Vector3(-4.99,2.317,11.28),Vector3(-4.158,2.723,10.76),32.,14.1,true],
	[Vector3(12.92,1.66,12.32),Vector3(11.56,2.12,6.84),48.,17.94,true],
	[Vector3(12.57,-6.39,-165.35),Vector3(13.73,-7.46,-162.84),31.,7.1,true]
]
var closeup:=-1
var focus=CameraAttributesPractical.new()
var focus_view:=-1
var land=preload("island.gd").new()
var air=preload("light.gd").new()
var camera=Camera3D.new()
var controls=preload("guide.gd").new()
var tree_model=preload("res://sakura/ancient/ancient.gd").new()
var spray=preload("res://sakura/ancient/sprays.gd").new()
var shrine=preload("../shrine/sanctuary.gd").new()
var stars=preload("../stars/starlight.gd").new()
var lake_art=preload("../lake/lake.gd").new()
var boat=preload("res://sakura/field/skiff.gd").new()
var field
var petals
var hour:=10.15
var frozen:=false
var moving_time:=true
var elapsed:=0.
var cinematic:=false
var flying:=false
var landing:=0.
var landing_duration:=0.
var height_offset:=0.
var low:=false
var view:=0
var here:=Vector3.ZERO
var angle:=Vector2.ZERO
var velocity:=Vector3.ZERO
var zoom:=42.
var gust:=.4
var breeze=preload("../spring/breeze.gd").new()
var gale_start:=-30.
var walker=preload("walker.gd").new()
var message:=""
var message_time:=0.

@export var interactive:=true
@export var use_grade:=true
@export var use_environment:=true
@export var use_sun:=true
var daylight=preload("../spring/daylight.gd").new()

func _ready():
	land.film_detail=true
	spray.film_detail=true
	var start=Time.get_ticks_msec()
	camera.current=interactive
	camera.attributes=focus
	add_child(camera)
	add_child(air)
	air.provide_environment=use_environment
	air.setup(camera)
	air.light.visible=use_sun
	add_child(land)
	land.setup(air.grain)
	add_child(boat)
	boat.position=Vector3(50.,-7.5,-88.)
	boat.rotation.y=-.14
	boat.setup()
	set_view(0)
	add_child(tree_model)
	tree_model.setup()
	add_child(spray)
	spray.setup()
	add_child(shrine)
	shrine.setup(land)
	field=preload("../meadow/meadow.gd").new()
	add_child(field)
	field.setup(land,camera,land.film_detail)
	petals=preload("res://sakura/squall/squall.gd").new()
	add_child(petals)
	petals.setup(land,camera)
	air.wet.set_shader_parameter("heights",petals.height_map)
	add_child(daylight)
	daylight.setup(self)
	add_child(lake_art)
	lake_art.setup(self)
	add_child(stars)
	stars.setup(self)
	add_child(controls)
	controls.visible=interactive
	if not interactive:
		set_process_unhandled_input(false)
		if camera.current:camera.clear_current(false)
	if interactive:
		if "star_start" in OS.get_cmdline_user_args():
			star_view()
			controls.visible=false
			print("Star start ",here," fov ",zoom," hour ",hour)
		elif "lake_start" in OS.get_cmdline_user_args():
			lake_postcard(KEY_F6)
			print("Lake start ",here," fov ",zoom," hour ",hour)
		walker.capture(self)
	_process(.0)
	print("Hill ready in ",Time.get_ticks_msec()-start," ms, ",RenderingServer.get_video_adapter_name())

func set_view(i:int,featured:=false):
	walker.reset()
	landing=0.
	var detail=i>=SHOTS.size()
	if detail:closeup=i-SHOTS.size()
	else:
		view=i
		closeup=-1
	focus_view=closeup if detail else -1
	var shot=DETAILS[closeup] if detail else SHOTS[i]
	flying=shot[4]
	here=shot[0]
	if not flying:here.y=land.ground(here.x,here.z)+1.61
	look(here,shot[1],shot[2])
	velocity=Vector3.ZERO
	if featured:
		hour=shot[3]
		if detail:return
		if i==2:gale_start=air.clock-.5
		if i==4:air.meteor_start=air.clock
		show_tip("%02d   %s      M   下一幅      V   只换机位      G   花吹雪"%[view+1,controls.VISTAS[view]])

func look(eye:Vector3,aim:Vector3,lens:float):
	here=eye
	camera.position=eye
	camera.look_at(aim)
	angle=Vector2(camera.rotation.y,camera.rotation.x)
	zoom=lens
	camera.fov=zoom

func lake_postcard(code:int):
	set_view(5)
	moving_time=false
	hour=17.38
	frozen=false
	if code==KEY_F6:
		look(Vector3(13.25,-5.76,-164.89),Vector3(3.,-1.,0.),49.)
		show_tip("霞光入水   ·   F7  一瓣入镜    F8  花待渡    [  ]  调整时刻")
	elif code==KEY_F7:
		var eye=Vector3(12.64,-6.4,-165.32)
		look(eye,eye+Vector3(.38,-1.08,2.53),31.)
		focus_view=2
		lake_art.replay(air.clock)
		show_tip("一瓣入镜   ·   F7  重播    F6  巨樱倒影")
	else:
		look(Vector3(-28.,-4.8,-113.),Vector3(-40.,-4.,-66.),51.)
		show_tip("花待渡   ·   T  恢复时间    Home  返回花丘")

func postcard(id:int):
	set_view(0)
	flying=true
	moving_time=false
	hour=10.12
	match id:
		0:look(Vector3(6.014188,1.237483,103.8253),Vector3(6.,24.,0.),42.)
		1:
			var eye=Vector3(13.1,land.ground(13.1,33.)+1.34,33.)
			look(eye,eye+Vector3(-.138,-.065,-1.),43.)
		2:look(Vector3(8.5,2.42,22.6),Vector3(12.81,2.97,4.18),27.6)
		3:
			hour=15.45
			look(Vector3(-4.99,1.653,10.),Vector3(5,20.,1.),88.)
	show_tip(["千年巨樱","春风拂樱","朱樱铃社","樱下拾光"][id]+"   ·   已固定时刻   T 恢复   Home 回花丘")

func focus_lens():
	var flower=Vector3(13.1,land.ground(13.1,33.)+1.34,33.)
	var gap=here.distance_to(flower)
	var angle_weight=smoothstep(.865,.97,(-camera.basis.z).dot(Vector3(-.138,-.065,-1.).normalized()))
	if not low and gap<1.32 and angle_weight>.001:
		focus.dof_blur_far_enabled=true
		focus.dof_blur_far_distance=2.21
		focus.dof_blur_far_transition=7.5
		focus.dof_blur_near_enabled=true
		focus.dof_blur_near_distance=1.907
		focus.dof_blur_near_transition=.67
		focus.dof_blur_amount=.036*angle_weight*(1.-smoothstep(.06,1.32,gap))
		return
	focus.dof_blur_near_enabled=false
	# The fixed close-up has a focus plane. Return to deep focus when roaming.
	var amount=1.
	if focus_view>=0 and not cinematic:
		var shot=DETAILS[focus_view]
		var direction=(shot[1]-shot[0]).normalized()
		amount=(1.-smoothstep(.08,.86,here.distance_to(shot[0])))*smoothstep(.88,.995,direction.dot(-camera.basis.z))
		if amount<.001:
			focus_view=-1
	focus.dof_blur_far_enabled=focus_view>=0 and not low
	if focus.dof_blur_far_enabled:
		focus.dof_blur_far_distance=[1.49,7.12,3.39][focus_view]
		focus.dof_blur_far_transition=[2.61,5.,3.6][focus_view]
		focus.dof_blur_amount=amount*[.165,.076,.092][focus_view]

func _process(delta):
	var dt=minf(delta,.066)
	if not frozen and not cinematic:
		if moving_time:hour=fposmod(hour+dt/40.,24.)
	elapsed+=dt
	message_time-=dt
	var previous=here
	if interactive and not cinematic:drive(dt)
	if interactive and not flying and landing<=0. and not walker.airborne and not frozen and not cinematic:
		petals.step(here,(here-previous)*Vector3(1.,0.,1.),air.clock)
	camera.fov=lerpf(camera.fov,zoom,1.-exp(-dt*13.))
	camera.rotation=Vector3(angle.y,angle.x,0.)
	camera.position=here
	focus_lens()
	air.change_time(hour,0. if frozen else dt)
	if not interactive:
		var active=get_viewport().get_camera_3d()
		if active and active!=camera:
			camera.global_transform=active.global_transform
			camera.fov=active.fov
			camera.near=active.near
			camera.far=active.far
			here=camera.position
	air.update_cam()
	daylight.illuminate(hour,low)
	field.track(here,low)
	land.atmosphere(air.day,air.warm,air.night,air.light_dir)
	var t=air.clock
	gust=breeze.advance(t,gale_start)
	stars.update()
	var cast=Vector3(air.star_x,air.star_power*(1.+.085*stars.wake),air.veil)
	land.ranges.set_shader_parameter("star_cast",cast)
	tree_model.heart.set_shader_parameter("star_cast",cast)
	tree_model.bark.set_shader_parameter("star_cast",cast)
	tree_model.bloom.set_shader_parameter("star_cast",cast)
	field.mat.set_shader_parameter("star_cast",cast)
	tree_model.bloom.set_shader_parameter("sky_fill",air.sky_fill)
	field.mat.set_shader_parameter("sky_fill",air.sky_fill)
	petals.starlight(cast)
	tree_model.animate(t,air.night,gust,air.light_dir)
	spray.animate(t,air.night,gust,air.light_dir)
	shrine.animate(t,air.night)
	boat.animate(t,air.night)
	field.mat.set_shader_parameter("warm",air.warm)
	field.animate(t,air.night,gust,air.light_dir)
	petals.animate(t,air.night,gust,air.light_dir)
	daylight.update_layers()
	lake_art.update()
	stars.finish()
	controls.show_status(self)

func star_view(lakeside:=false,stay:=false):
	if lakeside:
		lake_postcard(KEY_F6)
		look(Vector3(13.25,-5.76,-164.89),Vector3(3.,4.,0.),62.)
	elif not stay:set_view(4)
	moving_time=false
	hour=22.
	frozen=false
	air.show_galaxy=true
	air.gradual_bloom=true
	var dir=-camera.global_basis.z
	if lakeside:dir=Vector3(-.066,.25,1.)
	elif stay:
		var axis=Vector2(dir.x,dir.z)
		if axis.length_squared()<.0001:axis=Vector2(0.,-1.)
		dir=Vector3(axis.x,.25*axis.length(),axis.y)
	air.begin_starfall(dir)
	show_tip("星河渐生   ·   F9 花丘   F10 湖畔   Shift + F9 当前朝向   H 界面")

func play_starfall(keep_view:=false):
	var shot=SHOTS[4]
	var eye:Vector3=shot[0]
	eye.y=land.ground(eye.x,eye.z)+1.61
	if not keep_view:set_view(4)
	if not keep_view or hour<19. and hour>4.75:hour=shot[3]
	frozen=false
	air.begin_starfall(shot[1]-eye)
	var ending="银河绽放" if air.show_galaxy else "自然余辉"
	if air.show_galaxy and air.gradual_bloom:ending="星河渐生"
	show_tip(ending+"     ·     K   自然余辉     Ctrl + K   星河渐生     Shift   保留机位")

func show_tip(s:String):
	message=s
	message_time=3.6

func key(k)->float:
	return 1. if Input.is_physical_key_pressed(k) else 0.

func walkable(p:Vector3)->bool:
	if land.ground(p.x,p.z)<-7.35:return false
	if Vector2(p.x/6.8,p.z/5.15).length()<1.:return false
	for site in shrine.sites:
		if absf(p.x-site.x)<3.17*site.z and absf(p.z-site.y)<3.38*site.z:return false
	return true

func drive(dt):
	angle.x+=dt*(key(KEY_LEFT)-key(KEY_RIGHT))*1.45
	angle.y=clampf(angle.y+dt*(key(KEY_UP)-key(KEY_DOWN))*1.3,-1.5,1.5)
	hour=fposmod(hour+(key(KEY_BRACKETRIGHT)-key(KEY_BRACKETLEFT))*dt*2.,24.)
	var move=Basis.from_euler(Vector3(angle.y if flying else 0.,angle.x,0.))*Vector3(key(KEY_D)-key(KEY_A),0.,key(KEY_S)-key(KEY_W))
	if flying:move.y+=walker.flight_axis()
	var target=move.normalized()*(13. if flying else 4.9)*(2.64 if key(KEY_SHIFT) else 1.)
	var response=7. if walker.airborne else (10. if flying else 15.)
	velocity=velocity.lerp(target,1.-exp(-dt*response))
	if velocity.length_squared()<.00001 and landing<=0. and not walker.airborne:return
	var step=velocity*dt
	if flying:
		here+=step
		here.x=clampf(here.x,-181.,181.)
		here.z=clampf(here.z,-193.,181.)
		here.y=clampf(here.y,maxf(-7.1,land.ground(here.x,here.z)+.48),119.)
		return
	for axis in [Vector3.RIGHT,Vector3.BACK]:
		var p=here+step*axis
		if walkable(p):here=p
	var height=land.ground(here.x,here.z)+1.61
	if walker.airborne:
		here.y=walker.rise(here.y,height,dt)
	elif landing>0.:
		landing=maxf(0.,landing-dt)
		here.y=height+height_offset*smoothstep(0.,landing_duration,landing)
	else:here.y=lerpf(here.y,height,1.-exp(-dt*14.))

func _unhandled_input(event):
	if cinematic or not interactive:return
	walker.pointer(self,event)
	if event is InputEventMouseButton:
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom=clampf(zoom+(-3. if event.button_index==MOUSE_BUTTON_WHEEL_UP else 3.),20.,97.)
	if not (event is InputEventKey and event.pressed and not event.echo):return
	match event.physical_keycode:
		KEY_ESCAPE:
			controls.help.hide()
			walker.release()
		KEY_1,KEY_2,KEY_3,KEY_4:hour=[6.35,10.15,17.52,22.][event.physical_keycode-KEY_1]
		KEY_T:moving_time=not moving_time
		KEY_Z:frozen=not frozen
		KEY_SPACE:
			if not flying and landing<=0.:walker.jump()
		KEY_B:
			petals.set_density((petals.level+1)%3,low)
			show_tip("落樱    /    "+petals.NAMES[petals.level]+"      B   切换疏密      G   唤风")
		KEY_Y:
			petals.floating=not petals.floating
			show_tip("樱花浮游    ·    Y   恢复春日落樱" if petals.floating else "春日落樱    ·    Y   开启浮游")
		KEY_F9,KEY_F10:
			star_view(event.physical_keycode==KEY_F10,event.shift_pressed)
		KEY_K:
			air.show_galaxy=event.ctrl_pressed
			air.gradual_bloom=event.ctrl_pressed and not event.alt_pressed
			play_starfall(event.shift_pressed)
		KEY_G:
			frozen=false
			if air.clock<=breeze.impulse+6.1:
				show_tip("花吹雪     /     风还在吹")
				return
			gale_start=air.clock
			show_tip("花吹雪     /     风起")
		KEY_F:
			walker.reset()
			if flying:
				if not walkable(here):
					show_tip("这里无法落脚，飞到花径上方再按 F")
				else:
					height_offset=here.y-land.ground(here.x,here.z)-1.61
					landing_duration=clampf(.29+.063*absf(height_offset),.29,3.6)
					landing=landing_duration
					flying=false
			else:
				landing=0.
				flying=true
			velocity=Vector3.ZERO
		KEY_J:
			set_view(SHOTS.size()+(closeup+1)%DETAILS.size())
			show_tip(["枝上春色","铃下小祠","一瓣入水"][closeup]+"     J   下一处近景      Home   花丘")
		KEY_HOME:set_view(0)
		KEY_F6,KEY_F7,KEY_F8:
			lake_postcard(event.physical_keycode)
		KEY_F2,KEY_F3,KEY_F4,KEY_F5:
			postcard(event.physical_keycode-KEY_F2)
		KEY_V:set_view((view+1)%SHOTS.size())
		KEY_M:set_view((view+1)%SHOTS.size(),true)
		KEY_F1:
			controls.visible=true
			controls.help.visible=not controls.help.visible
		KEY_H:controls.visible=not controls.visible
		KEY_P:
			low=not low
			petals.set_density(petals.level,low)
			get_viewport().scaling_3d_scale=.73 if low else 1.
			show_tip("流畅 · 73%" if low else "星照千樱 · 高画质")
			air.light.directional_shadow_max_distance=93. if low else 181.
			air.simple=low
			air.env.ssao_enabled=not low
			air.env.volumetric_fog_enabled=not low
		KEY_F11:
			var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _exit_tree():
	walker.release()

func _notification(what):
	if interactive and what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		if walker:walker.release()
		velocity=Vector3.ZERO
