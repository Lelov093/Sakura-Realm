extends "ancient.gd"
## Drop-in tree. The host owns the camera, sun, environment and player input.
@export var sun_direction:=Vector3(-.75,.79,-.78)
@export_range(0.,1.) var wind:=.36
@export_range(0.,1.) var night_amount:=0.
@export var petal_detail:=true
var breeze=preload("../spring/breeze.gd").new()
var seconds:=0.
var detail:=ShaderMaterial.new()

func _ready():
	setup()
	if petal_detail:
		detail.shader=preload("../spring/relief.gdshader")
		preload("relief.gd").populate(self,detail)
	breeze.connect_materials([bark,heart,bloom,detail])
	_process(0.)

func _process(delta):
	seconds+=delta
	breeze.advance(seconds,-40.)
	var sun=(global_basis.orthonormalized().inverse()*sun_direction).normalized()
	animate(seconds,night_amount,wind,sun)
	if detail.shader:
		detail.set_shader_parameter("clock",seconds)
		detail.set_shader_parameter("gust",wind)
		detail.set_shader_parameter("night",night_amount)
		detail.set_shader_parameter("sun",sun)
	for m in [bloom,bark,heart,detail]:
		if m.shader:m.set_shader_parameter("dusk",night_amount)
