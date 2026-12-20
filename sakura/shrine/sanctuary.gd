extends "ornaments.gd"

# UV0 on these meshes is unused. Mark entire triangles in their local frame.
# Timber, roof petals, steps and the round paper window stay fixed.
var moving=0
var eave=false
var marked=[0,0,0,0,0]

func fixture(side:float):
	moving=1 if side<0. else 2
	super.fixture(side)
	moving=0

func chime():
	moving=3
	super.chime()
	moving=0
	eave=true

func facade():
	super.facade()
	eave=false

func tri(a:Vector3,b:Vector3,c:Vector3,color:Color):
	var key=moving
	if eave:
		var center=(a+b+c)/3.
		if absf(center.x-3.23)<.14 and center.z>2.66 and center.z<3.16 and center.y>2.31:
			key=4
		elif absf(absf(center.x-DOOR)-1.062)<.09 and absf(center.z-2.781)<.08 and (absf(center.y-3.098)<.08 or absf(center.y-2.415)<.058):
			key=1 if center.x<DOOR else 2
	if key==0 and color==Color.RED and absf(a.z-2.781)<.31 and absf(a.y-2.727)<.31:
		key=1 if a.x<DOOR else 2
	marked[key]+=1
	st.set_uv(Vector2(key,0.))
	super.tri(a,b,c,color)

func animate(t,night):
	super.animate(t,night)
	lamp.set_shader_parameter("breeze",t)
