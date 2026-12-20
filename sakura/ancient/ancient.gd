extends Node3D
## The ancient cherry is a single scene with fused roots and hand-placed crowns.

const SCULPT := preload("res://sakura/ancient/haru.glb")
const BARK := preload("res://sakura/spring/bark.gdshader")
const FLOWER := preload("res://sakura/spring/crown.gdshader")

var bark := ShaderMaterial.new()
var heart := ShaderMaterial.new()
var bloom := ShaderMaterial.new()

func setup() -> void:
	var tree := SCULPT.instantiate()
	add_child(tree)
	bark.shader = BARK
	bark.set_shader_parameter("rind", preload("res://sakura/ancient/rind.png"))
	heart.shader = BARK
	heart.set_shader_parameter("rind", preload("res://sakura/ancient/rind.png"))
	heart.set_shader_parameter("fused", true)
	bloom.shader = FLOWER
	bloom.set_shader_parameter("buds", preload("res://sakura/ancient/buds.png"))
	for part in ["Heartwood", "Scaffold", "Twigs", "Crown"]:
		var mesh := tree.find_child(part, true, false) as MeshInstance3D
		mesh.material_override = bloom if part == "Crown" else (heart if part == "Heartwood" else bark)
		mesh.extra_cull_margin = 1.5
		# Preserve every hand-shaped spray, including its lighting coordinates.
		mesh.lod_bias = 3.6 if part == "Heartwood" else 8.
		if part == "Heartwood":
			var litter=preload("root_litter.gd").new()
			add_child(litter)
			litter.populate(mesh)
		if part == "Twigs":
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func animate(t: float, night: float, gust: float, sun: Vector3) -> void:
	for material in [bark, heart, bloom]:
		material.set_shader_parameter("clock", t)
		material.set_shader_parameter("night", night)
		material.set_shader_parameter("gust", gust)
		material.set_shader_parameter("sun", sun)
