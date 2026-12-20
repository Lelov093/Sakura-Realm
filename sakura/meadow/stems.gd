## Keep VI positions, seed, topology and UVs. On the two portrait meshes only,
## encode the owning stem index in the previously unused vertex alpha channel.
extends "tissue.gd"

var heads=PackedVector4Array()
var current=-1
var clump=false
var in_bud=false

func _clump(close:bool,far_away:=false,portrait:=false)->ArrayMesh:
	clump=true
	var mesh=super._clump(close,far_away,portrait)
	clump=false
	return mesh

func stalk(s,a,b,bend,initial:=0.):
	# The hand-placed III group passes its stalk immediately before its bloom.
	if not clump and not in_bud and is_equal_approx(a.x,b.x-.128) and is_equal_approx(a.z,b.z):
		current=heads.size()
	super.stalk(s,a,b,bend,initial)

func bloom(s,o,n,x,z,r,tint,bend,catch):
	if current>=0:
		heads.append(Vector4(o.x,o.y,o.z,r))
	super.bloom(s,o,n,x,z,r,tint,bend,catch)
	current=-1

func bud(s,p,d,r,tint,bend):
	in_bud=true
	if not clump and r<=.205:
		current=heads.size()
		heads.append(Vector4(p.x,p.y,p.z,-r))
	super.bud(s,p,d,r,tint,bend)
	current=-1
	in_bud=false

func pendant(s,p:Vector3,r:float,lean:float):
	if not clump:
		# Clear the front lip of the neighbouring tilted corolla at peak wind.
		# Move the complete curved stem with the bud, preserving its attachment.
		p.z+=.078 if lean>0. else .056
		current=heads.size()
		heads.append(Vector4(p.x,p.y,p.z,-r))
	super.pendant(s,p,r,lean)
	current=-1

func _vert(s:SurfaceTool,p:Vector3,n:Vector3,tint:Color,uv:Vector2,kind:float,bend:float):
	if current>=0:tint.a=(current+1)/255.
	super._vert(s,p,n,tint,uv,kind,bend)
