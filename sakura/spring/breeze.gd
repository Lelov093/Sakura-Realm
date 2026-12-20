extends RefCounted
## Scene-local fronts in seconds. Anchored to the meadow, independent of the player.
## x = peak time, y = inverse duration, z = power, w = crosswind.
var front := Vector4(5.95,1.,.89,.27)
var impulse := -40.
var targets:Array[ShaderMaterial]=[]
var cycle := 0
var last_trigger := -40.
var rng := RandomNumberGenerator.new()

func _init():
	rng.seed=31573

func connect_materials(materials):
	for m in materials:
		if m and m not in targets:targets.append(m)
	upload()

func upload():
	for m in targets:
		m.set_shader_parameter("wind_front",front)
		m.set_shader_parameter("impulse",impulse)

func advance(t:float,trigger:float)->float:
	var changed=false
	# Allow all delayed tails to settle before replacing a front.
	while t>front.x+9.:
		cycle+=1
		front=Vector4(front.x+rng.randf_range(13.8,20.7),rng.randf_range(.905,1.23),
				rng.randf_range(.60,.96),rng.randf_range(-.08,.48))
		changed=true
	if trigger!=last_trigger:
		last_trigger=trigger
		if trigger>impulse+6.1:
			impulse=trigger+3.64
			changed=true
	if changed:upload()
	var age=(t-front.x)*front.y
	var pulse=front.z*smoothstep(-2.65,.0,age)*(1.-smoothstep(.0,3.66,age))
	var forced=smoothstep(-3.61,-.26,t-impulse)*(1.-smoothstep(.28,5.,t-impulse))
	var ambient=.246+.045*sin(.601*t)+.027*sin(.891*t+.41)+.301*pulse
	# This integrated carrier controls global transport and density. Local drag,
	# bending and release are sampled at the actual receiver in wind.gdshaderinc.
	return lerpf(ambient,1.,forced)
