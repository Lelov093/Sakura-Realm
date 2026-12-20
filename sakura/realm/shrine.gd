extends Node3D
## Hand-built carpentry in metres. One batched timber mesh and a bank of shoji.

const WOOD=Color("984328")
const DARK=Color("482134")
const LACQUER=Color("b83624")
const TILE=Color("35425c")
const EDGING=Color("73849e")
const METAL=Color("ffc366")
var st:SurfaceTool
var glass=StandardMaterial3D.new()
var panes:Array[Transform3D]=[]
var lights:Array[OmniLight3D]=[]
var rng=RandomNumberGenerator.new()
var pose:Transform3D
var sites:Array[Vector3]=[]

func tri(a:Vector3,b:Vector3,c:Vector3,color:Color):
	var n=(b-a).cross(c-a).normalized()
	st.set_normal((pose.basis*n).normalized())
	st.set_color(color.srgb_to_linear())
	for p in [c,b,a]:st.add_vertex(pose*p)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,color:Color):
	tri(a,b,c,color)
	tri(a,c,d,color)

func box(p:Vector3,d:Vector3,color:Color,rot:=Basis.IDENTITY):
	var x=rot.x*d.x*.5
	var y=rot.y*d.y*.5
	var z=rot.z*d.z*.5
	var tint=color*rng.randf_range(.925,1.06)
	tint.a=1.
	quad(p-x-y+z,p+x-y+z,p+x+y+z,p-x+y+z,tint)
	quad(p+x-y-z,p-x-y-z,p-x+y-z,p+x+y-z,tint)
	quad(p+x-y+z,p+x-y-z,p+x+y-z,p+x+y+z,tint)
	quad(p-x-y-z,p-x-y+z,p-x+y+z,p-x+y-z,tint)
	quad(p-x+y+z,p+x+y+z,p+x+y-z,p-x+y-z,tint)
	quad(p-x-y-z,p+x-y-z,p+x-y+z,p-x-y+z,tint)

func beam(p:Vector3,q:Vector3,w:float,h:float,color:Color):
	box((q+p)*.5,Vector3(w,(q-p).length(),h),color,Basis(Quaternion(Vector3.UP,(q-p).normalized())))

func window(p:Vector3,d:Vector3):
	panes.append(pose*Transform3D(Basis.from_scale(d),p))

func roofpoint(u:float,v:float,side:float)->Vector3:
	return Vector3(u*(2.69+.56*v),5.29-2.28*v+.63*v*v+pow(absf(u),4.)*(.139+.29*v),side*2.99*v)

# Turned brasswork, braided rice straw, folded streamers and a bell pull.
func turned(p:Vector3,profile:Array,tint:Color,sides:=20):
	for i in sides:
		var a=TAU*i/sides
		var b=TAU*(i+1)/sides
		var u=Vector3(cos(a),0,sin(a))
		var v=Vector3(cos(b),0,sin(b))
		for j in range(1,profile.size()):
			var l=profile[j-1]
			var h=profile[j]
			var y=p+Vector3.UP*l.y
			var z=p+Vector3.UP*h.y
			quad(y+u*l.x,z+u*h.x,z+v*h.x,y+v*l.x,tint)

func festoon(x:float)->Vector3:
	return Vector3(x,2.92+.065*x*x,2.29)

func adorn():
	var straw=Color("d79853")
	var silk=Color("fff3dc")
	for j in 3:
		var last:Vector3
		for i in 157:
			var x=i*.031-2.418
			var a=j*TAU/3.+x*23.
			var p=festoon(x)+Vector3(0,cos(a),sin(a))*(.046-.004*x*x)
			if i:beam(last,p,.058,.059,straw.lerp(METAL,.28*j))
			last=p
	for x in [-1.96,-1.18,-.49,.49,1.18,1.96]:
		var p=festoon(x)+Vector3(0,.02,.072)
		for j in 5:
			var q=p+Vector3(-.058 if j%2 else .106,-.061 if j%2 else -.099,.031)
			quad(p-Vector3.RIGHT*.069,q-Vector3.RIGHT*.069,q+Vector3.RIGHT*.069,p+Vector3.RIGHT*.069,silk if j%2==0 else Color("dbcbd0"))
			p=q
	var hub=Vector3(0,2.68,2.44)
	beam(Vector3(0,3.34,2.3),hub,.049,.059,METAL)
	turned(hub,[Vector2(.005,-.158),Vector2(.136,-.093),Vector2(.19,.0),Vector2(.164,.113),Vector2(.092,.167),Vector2(.001,.18)],Color("c3853b"))
	for y in [-.024,.027]:
		turned(hub+Vector3.UP*y,[Vector2(.188,-.016),Vector2(.206,0),Vector2(.181,.016)],METAL)
	for j in 3:
		var last:Vector3
		for k in 76:
			var a=j*TAU/3.+k*.47
			var p=hub+Vector3(.032*cos(a),-.14-k*.017,.032*sin(a)+.003*k)
			if k:beam(last,p,.053,.049,silk if j==0 else LACQUER)
			last=p
	var knot=hub+Vector3(0,-1.416,.225)
	turned(knot,[Vector2(.074,-.071),Vector2(.086,0),Vector2(.065,.062)],METAL,12)
	for i in 22:
		var dir=Vector3(cos(i*2.4),0,sin(i*2.4))
		beam(knot+dir*.046,knot+dir*.101-Vector3.UP*rng.randf_range(.21,.27),.023,.021,straw)
	for side in [-1.,1.]:
		for row in [-1,0,1]:
			for i in range(1,5):
				box(Vector3(row*1.32,.66+.115*i,side*1.703),Vector3(1.27,.097,.054),WOOD)
		for x in [-1.74,1.74]:
			for i in [-1,0,1]:
				box(Vector3(x,2.94+.121*i,side*2.42),Vector3(.304,.014,.275),DARK)
			beam(Vector3(x,3.21,side*2.42),Vector3(x,3.82,side*2.42),.026,.026,METAL)
		for j in range(-5,6):
			var p=Vector3(j*.437,3.49,side*2.53)
			box(p,Vector3(.157,.162,.67),WOOD)
			box(p+Vector3(0.,0.,.34*side),Vector3(.118,.137,.025),METAL)

func stone_lantern(p:Vector3):
	var stone=Color("787783")
	box(p,Vector3(.61,.39,.61),stone)
	turned(p,[Vector2(.265,.18),Vector2(.202,.3),Vector2(.112,.37),Vector2(.084,.86),Vector2(.25,.956),Vector2(.262,1.01)],stone,8)
	window(p+Vector3.UP*1.18,Vector3(.266,.348,.266))
	for x in [-.166,.166]:
		for z in [-.166,.166]:
			box(p+Vector3(x,1.18,z),Vector3(.075,.36,.075),stone)
	for j in [-.11,.0,.11]:
		box(p+Vector3(0,1.18+j,0),Vector3(.313,.021,.313),DARK)
	for side in [-1.,1.]:
		box(p+Vector3(.141*side,1.18,0),Vector3(.023,.343,.019),DARK)
		box(p+Vector3(0,1.18,side*.141),Vector3(.019,.343,.023),DARK)
	turned(p,[Vector2(.24,1.34),Vector2(.42,1.37),Vector2(.21,1.49),Vector2(.117,1.58),Vector2(.075,1.59),Vector2(.107,1.67),Vector2(.006,1.813)],Color("565764"),8)
	var bulb=OmniLight3D.new()
	bulb.position=p+Vector3.UP*1.19
	bulb.light_color=Color("ff9953")
	bulb.omni_range=2.7
	lights.append(bulb)
	add_child(bulb)

func bank(p:Vector3,w:float,d:float,yaw:float,count:int):
	var rot=Basis(Vector3.UP,yaw)
	for i in count:
		var side=1. if i%2 else -1.
		var origin=p+rot*Vector3(side*(w-.04)*pow(rng.randf(),.34),rng.randf_range(.006,.016),rng.randf_range(-d,d))
		var a=Basis(Vector3.UP,rng.randf()*TAU)
		var x=a.x*rng.randf_range(.014,.037)
		var z=a.z*rng.randf_range(.029,.052)
		var color=Color("ec6997").lerp(Color("ffefe0"),rng.randf())
		var up=Vector3.UP*.007
		for sign_x in [-1.,1.]:
			var wing=x*sign_x
			var cheek=origin+wing*.95+up+z*.14
			var tip=origin+z*.77+up
			quad(origin-z,origin+wing*.68-z*.47,cheek,tip,color)
			quad(tip,cheek,origin+wing*.77+z*.72+up,origin+wing*.34+z+up,color)

func hall(p:Vector3,yaw:float,s:float):
	pose=Transform3D(Basis(Vector3.UP,yaw).scaled_local(Vector3.ONE*s),p)
	sites.append(Vector3(p.x,p.z,s))
	box(Vector3(0,-.32,0),Vector3(5.48,1.26,5.18),Color("64606b"))
	for i in 4:
		box(Vector3(0,.07+i*.145,3.23-i*.28),Vector3(2.93-i*.1,.16,.43),Color("988886"))
	for i in 26:
		box(Vector3(0,.51,i*.2-2.5),Vector3(5.65,.18,.193),WOOD)
	box(Vector3(0,2.,0),Vector3(4.21,2.9,3.38),DARK)
	for side in [-1.,1.]:
		for row in range(-1,2):
			window(Vector3(row*1.32,2.04,side*1.72),Vector3(1.22,1.61,.051))
			for j in range(-2,3):
				box(Vector3(row*1.32+j*.23,2.04,side*1.77),Vector3(.037,1.66,.044),DARK)
		window(Vector3(side*2.124,2.,0),Vector3(.04,1.59,2.95))
		for i in range(-6,7):
			box(Vector3(2.163*side,2.04,i*.23),Vector3(.047,1.72,.035),WOOD)
		for y in [1.18,1.54,1.96,2.39,2.88]:
			box(Vector3(0,y,side*1.811),Vector3(4.31,.055,.066),DARK)
			box(Vector3(side*2.18,y,0),Vector3(.054,.056,3.13),DARK)
		for x in [-2.43,-.66,.66,2.43]:
			var z=side*(2.08 if absf(x)>2. else 1.83)
			box(Vector3(x,2.09,z),Vector3(.174,3.36,.18),LACQUER)
			for y in [.76,3.28,3.47]:
				box(Vector3(x,y,z),Vector3(.236,.116,.235),METAL if y==3.28 else DARK)
			box(Vector3(x,3.55,z),Vector3(.55,.16,.32),LACQUER)
		for z in [-2.42,2.42]:
			box(Vector3(2.55*side,1.02,z),Vector3(.138,.89,.138),WOOD)
			box(Vector3(2.55*side,1.47,z),Vector3(.17,.065,.17),METAL)
			box(Vector3(2.08*side,1.31,z),Vector3(1.17,.105,.12),LACQUER)
			var hook=Vector3(1.74*side,2.94,z)
			window(hook,Vector3(.27,.49,.245))
			for dy in [-.25,.25,.33]:
				box(hook+Vector3(0,dy,0),Vector3(.325,.049,.31),DARK)
			for dx in [-.152,.152]:
				box(hook+Vector3(dx,0,0),Vector3(.023,.55,.265),DARK)
		for y in [1.16,1.31]:
			box(Vector3(2.55*side,y,0),Vector3(.097,.1,4.97),LACQUER)
		box(Vector3(0,3.36,2.*side),Vector3(5.57,.21,.29),LACQUER)
		box(Vector3(0,3.72,2.*side),Vector3(5.42,.36,.42),DARK)
		for j in 11:
			var a=j/11.
			var b=(j+1.)/11.
			for k in 36:
				var u=k/18.-1.
				var v=u+1./18.
				var left=roofpoint(u,a,side)
				var right=roofpoint(v,a,side)
				var far=roofpoint(v,b,side)
				var near=roofpoint(u,b,side)
				var tint=TILE.lerp(EDGING,.08+rng.randf()*.17)
				if side>0.:quad(left,near,far,right,tint)
				else:quad(left,right,far,near,tint)
				beam(left,near,.065,.069,EDGING)
				if j==10:
					beam(near,far,.21,.18,WOOD)
					beam(near+Vector3.UP*.08,far+Vector3.UP*.08,.096,.225,EDGING)
				if k==0 or k==35:beam(left,near,.125,.21,EDGING)
			for g in [-1.,1.]:
				var a1=roofpoint(g,a,side)
				var a2=roofpoint(g,b,side)
				quad(a1,a2,Vector3(a2.x,3.57,a2.z),Vector3(a1.x,3.57,a1.z),DARK)
				beam(a1,a2,.16,.184,WOOD)
		box(Vector3(side*2.8,5.56,0),Vector3(.19,.39,.282),METAL)
	box(Vector3(0,5.4,0),Vector3(5.61,.21,.31),EDGING)
	adorn()
	for i in 4:bank(Vector3(0,.15+i*.145,3.23-i*.28),1.465-.05*i,.174,0.,117)
	var lamp=OmniLight3D.new()
	lamp.position=pose*Vector3(0,2.47,2.69)
	lamp.light_color=Color("ff9f4e")
	lamp.omni_range=8.*s
	lamp.omni_attenuation=.86
	lights.append(lamp)
	add_child(lamp)

func setup(land):
	rng.seed=981
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	hall(Vector3(11.5,.0,4.4),.06,1.)
	for a in [Vector3(-50.,.97,-39.),Vector3(-34.,1.3,-46.)]:
		hall(Vector3(a.x,land.ground(a.x,a.z)+.23,a.z),PI+.29,a.y)
	pose=Transform3D.IDENTITY
	for i in 19:
		var z=8.14+i*.536
		var x=land.path_x(z)
		var center=Vector3(x,land.ground(x,z)+.014,z)
		var width=rng.randf_range(1.48,1.91)
		var yaw=.38+rng.randf_range(-.13,.13)
		box(center,Vector3(width,.09,.423),Color("997f81"),Basis(Vector3.UP,yaw))
		bank(center+Vector3.UP*.045,width*.5,.175,yaw,72)
	for z in [10.4,19.8]:
		for side in [-1.,1.]:
			var x=land.path_x(z)+side*1.935
			stone_lantern(Vector3(x,land.ground(x,z),z))
	var mat=ShaderMaterial.new()
	mat.shader=preload("joinery.gdshader")
	mat.set_shader_parameter("grain",land.grain)
	st.set_material(mat)
	st.index()
	var frame=MeshInstance3D.new()
	frame.mesh=st.commit()
	add_child(frame)
	st=null
	glass.albedo_color=Color("ffd597")
	glass.emission_enabled=true
	glass.emission=Color("ff9731")
	var windows=MultiMesh.new()
	windows.transform_format=MultiMesh.TRANSFORM_3D
	windows.mesh=BoxMesh.new()
	windows.instance_count=panes.size()
	for i in panes.size():windows.set_instance_transform(i,panes[i])
	var lit=MultiMeshInstance3D.new()
	lit.multimesh=windows
	lit.material_override=glass
	add_child(lit)

func animate(t,night):
	glass.emission_energy_multiplier=.14+night*(1.66+.079*sin(t*2.1))
	for light in lights:light.light_energy=(.11+night*(2.17+.054*sin(t*2.1)))*(.47 if light.omni_range<3. else 1.)
