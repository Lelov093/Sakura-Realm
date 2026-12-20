## Hanamachi. Local origin is the deck centre. Front looks towards -Z.
## Use the film's joinery primitives, without any shrine silhouette or facade.
extends "../shrine/bell_shrine.gd"

const DECK=.94
const PLACE=Vector3(-36.55,-7.5+DECK,-63.75)
const YAW_BANK=-.36
const PLANK=Color("ad6951")
const OAK=Color("733e38")
const EDGE=Color("d48b54")
const CAP=Color("384064")
const BRASS=Color("c08a55")
const PIER=10.5
var timber=ShaderMaterial.new()
var paper_parts:Array[Node3D]=[]

# UV2.x selects the material; UV2.y is the wood grain direction.
func surface(kind:float,axis:=0.):
	st.set_uv2(Vector2(kind,axis))

func setup(land):
	name="Hanamachi"
	position=PLACE
	rotation.y=YAW_BANK
	rng.seed=141125
	pose=Transform3D.IDENTITY
	timber.shader=preload("landing.gdshader")
	timber.set_shader_parameter("grain",land.grain)
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	platform()
	shelter()
	hip_roof()
	stepping_stones(land)
	finish_mesh("Shore pavilion",timber)
	for side in [-1.,1.]:paper_lantern(side)

func platform():
	surface(0)
	for row in 20:
		box(Vector3(0,-.048,-1.90+row*.2),Vector3(5.94,.096,.191),PLANK)
	for side in [-1.,1.]:
		box(Vector3(0,-.161,side*1.9),Vector3(5.98,.214,.18),OAK)
		for x in [-2.76,0.,2.76]:
			var leg=Vector3(x,0,side*1.84)
			surface(0,1)
			box(leg-Y*.8,Vector3(.23,1.34,.23),OAK)
			surface(2)
			box(leg-Y*.32,Vector3(.25,.066,.25),CAP)
		surface(0,2)
		box(Vector3(side*2.872,-.128,0),Vector3(.18,.24,4.08),OAK)
		surface(0)
	surface(4)
	bank(Vector3.ZERO,2.91,1.96,0,148)
	# Angled slip. Two shallow treads descend from the pavilion to the planks.
	var turn=.594
	pose=Transform3D(Basis(Y,-turn),Vector3(.375,0,-2.02))
	surface(0)
	for i in range(6,42):
		box(Vector3(0,-.591,-.125-i*.25),Vector3(1.71,.102,.238),PLANK)
	for i in 3:
		# Skew the top tread flush with the fascia. Ease the others into the pier.
		var h=-.135*(i+1)
		var a=Vector3(-.855,h,.587-.694*i)
		var b=Vector3(.855,h,-.562-.311*i)
		var c=Vector3(.855,h,b.z-.305)
		var d=Vector3(-.855,h,a.z-.688)
		quad(a,b,c,d,PLANK)
		for edge in [[a,b],[b,c],[c,d],[d,a]]:
			quad(edge[0],edge[1],edge[1]-Y*(.6+h),edge[0]-Y*(.6+h),OAK)
	for side in [-1.,1.]:
		surface(0,2)
		box(Vector3(.66*side,-.69,-PIER/2),Vector3(.195,.167,PIER),OAK)
		for j in 4:
			var p=Vector3(side*.68,0,-1.88-2.78*j)
			surface(0,1)
			box(p-Y*1.374,Vector3(.216,1.49,.216),OAK)
			surface(2)
			box(p-Y*.806,Vector3(.231,.068,.231),CAP)
	# Turned mooring posts with bronze collars and hemp lashings.
	for p in [Vector3(-.68,-.54,-10.22),Vector3(.68,-.54,-6.13)]:
		surface(0,1)
		turned(p,[Vector2(.151,0),Vector2(.142,.42),Vector2(.124,.46),Vector2(0,.46)],OAK)
		surface(2)
		turned(p,[Vector2(.146,.347),Vector2(.15,.396),Vector2(.142,.417)],BRASS)
		for j in 4:
			var y=.062+.037*j
			turned(p,[Vector2(.145,y),Vector2(.17,y+.018),Vector2(.145,y+.036)],Color("c88b60"))
	surface(4)
	bank(Vector3(0,-.54,-6.),.81,4.38,0,77)
	pose=Transform3D.IDENTITY

func shelter():
	for side in [-1.,1.]:
		var x=side*2.27
		surface(0)
		box(Vector3(0,2.526,side*1.484),Vector3(5.59,.195,.23),OAK)
		box(Vector3(0,2.642,side*1.484),Vector3(5.76,.055,.245),EDGE)
		surface(0,2)
		box(Vector3(x,2.398,0),Vector3(.194,.148,3.81),OAK)
		for z in [-1.484,1.484]:
			var p=Vector3(x,0,z)
			surface(0,1)
			box(p+Y*1.24,Vector3(.194,2.48,.194),OAK)
			surface(2)
			box(p+Y*.135,Vector3(.227,.27,.227),CAP)
			for y in [.265,2.215]:
				box(p+Y*y,Vector3(.232,.043,.232),BRASS)
			surface(0)
			box(p+Y*2.296,Vector3(.344,.111,.346),PLANK)
			beam(p+Y*1.96,p+Y*2.495-X*.6*side,.113,.128,OAK)
			beam(p+Y*1.91,p+Y*2.397-Z*signf(z)*.51,.112,.126,OAK)
		# Open sides with a low sill, leaving the shore approach clear.
		surface(0,2)
		for y in [.23,.81]:
			box(Vector3(x,y,0),Vector3(.117,.096,2.96),PLANK)
		surface(0,1)
		for i in range(-4,5):
			box(Vector3(x,.52,i*.31),Vector3(.051,.55,.051),OAK)
	# An empty bench, clear of the rear path.
	for x in [-1.23,0.,1.23]:
		surface(0,1)
		for z in [.02,.491]:
			box(Vector3(x,.226,z),Vector3(.126,.452,.132),OAK)
		beam(Vector3(x,.38,.49),Vector3(x,1.06,.61),.084,.095,OAK)
	surface(0)
	for i in 4:box(Vector3(0,.477,.007+i*.17),Vector3(3.11,.085,.156),PLANK)
	for i in 2:box(Vector3(0,.767+.184*i,.512+i*.034),Vector3(3.085,.147,.074),PLANK,Basis(X,.17))
	surface(4)
	bank(Vector3(0,.52,.255),1.48,.268,0,19)

# Four ruled slopes share the same curved hips. A short ridge gives way
# to convex tile rolls, a shallow concave pitch and a restrained lifted tip.
func tile_point(face:int,u:float,t:float)->Vector3:
	var h=2.824+1.32*pow(1.-t,1.79)+.273*pow(absf(u),3.5)*t*t
	var x=1.01+2.52*t
	var z=2.52*t
	var p=Vector3(x*u,h,z) if face%2==0 else Vector3(x,h,-z*u)
	if face>=2:p.x=-p.x;p.z=-p.z
	return p

func hip_roof():
	for side in 4:
		var cols=30 if side%2==0 else 22
		for i in cols:
			var a=2.*i/cols-1.
			var b=2.*(i+1)/cols-1.
			var shade=SLATE.lerp(RIDGE,rng.randf_range(.0,.72))
			for j in 12:
				var t=j/12.
				var v=(j+1)/12.
				var p=tile_point(side,a,t)
				var q=tile_point(side,b,t)
				var r=tile_point(side,b,v)
				var s=tile_point(side,a,v)
				surface(1)
				var drop=Y*(.005 if j>0 else 0.)
				quad(p-drop,q-drop,r,s,shade)
				if j>0:quad(p,q,q-drop,p-drop,CAP)
				if i>0 and (j>0 or side%2==0):
					tube(p,s,.037,EDGING,7)
				if not i:tube(p+Y*.045,s+Y*.045,.101,CAP,10)
				surface(0)
				quad(p-Y*.115,q-Y*.115,r-Y*.115,s-Y*.115,OAK)
				if i%2==0 and j>4:beam(p-Y*.146,s-Y*.146,.066,.082,PLANK)
				if j==11:
					quad(s,r,r-Y*.18,s-Y*.18,OAK)
					tube(s-Y*.144,r-Y*.144,.028,EDGE,7)
					surface(1)
					tube(s,r,.052,RIDGE,9)
			if not i:
				var end=tile_point(side,-1.,1.)
				var tip=end+(end-tile_point(side,-1.,.94))*.77+Y*.115
				tube(end+Y*.045,tip,.111,CAP,12,.066)
				surface(2)
				tube(tip,tip+Y*.053,.067,BRASS)
	surface(1)
	tube(Vector3(-1.18,4.19,0),Vector3(1.18,4.19,0),.123,CAP,14)
	for s in [-1.,1.]:
		tube(Vector3(1.08*s,4.2,0),Vector3(1.31*s,4.34,0),.14,CAP,12,.086)
		surface(0,1)
		box(Vector3(1.01*s,3.33,0),Vector3(.173,1.46,.178),OAK)
		surface(0,2)
		box(Vector3(1.01*s,2.648,0),Vector3(.156,.17,3.24),OAK)
		surface(1)

func paper_lantern(side:float):
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface(2)
	tube(Vector3.ZERO,-Y*.215,.024,DARK)
	var p=-Y*.509
	for y in [-.29,.25]:
		turned(p+Y*y,[Vector2(0.,0),Vector2(.157,0),Vector2(.161,.054),Vector2(.003,.054)],OAK)
	surface(3)
	var form=[]
	for i in 19:
		var t=i/18.
		form.append(Vector2(.14+.098*pow(sin(PI*t),.54),-.26+.52*t))
	turned(p,form,Color("ffdfb9"),28)
	surface(2)
	turned(p-Y*.303,[Vector2(.16,.009),Vector2(.16,.024)],BRASS)
	tube(p-Y*.294,p-Y*.39,.012,BRASS)
	turned(p-Y*.391,[Vector2(.025,0),Vector2(.03,.041),Vector2(.023,.054)],BRASS)
	tube(p-Y*.395,p-Y*.522,.016,WINE,10,.03)
	finish_mesh("Washi",timber)
	var lantern=get_child(-1)
	lantern.position=Vector3(side*1.702,2.48,-1.492)
	paper_parts.append(lantern)
	var light=OmniLight3D.new()
	light.light_color=Color("ff9b50")
	light.omni_range=3.13
	light.position=p
	lantern.add_child(light)
	lights.append(light)

func animate(t,night):
	timber.set_shader_parameter("evening",night)
	for i in paper_parts.size():
		paper_parts[i].rotation.z=.029*sin(2.07*t+i*.72)+.012*sin(3.67*t+i)
		lights[i].light_energy=night*3.97

static func approach(t:float)->Vector2:
	return Vector2(-39.14+15.74*t+2.22*sin(8.9*t),-60.46+23.2*t)

func stepping_stones(land):
	var start=to_local(Vector3(-39.14,land.ground(-39.14,-60.46),-60.46))
	surface(0)
	for i in 9:
		box(Vector3(start.x,start.y*i*.125-.056,2.12+i*.238),Vector3(1.65,.102,.229),PLANK)
	for x in [-.63,.63]:beam(Vector3(start.x+x,-.136,1.89),Vector3(start.x+x,start.y-.136,4.17),.163,.121,OAK)
	surface(5)
	for i in 40:
		var t=i/40.
		var pt=approach(t)
		var d=(approach(t+.01)-pt).normalized()
		var pos=Vector3(pt.x,land.ground(pt.x,pt.y)+.004,pt.y)
		var normal=Vector3(land.ground(pt.x-.25,pt.y)-land.ground(pt.x+.25,pt.y),.5,land.ground(pt.x,pt.y-.25)-land.ground(pt.x,pt.y+.25)).normalized()
		var rot=global_basis.inverse()*Basis(Quaternion(Y,normal))*Basis(Y,atan2(d.x,d.y)+rng.randf_range(-.09,.09))
		box(to_local(pos)-Y*.044,Vector3(rng.randf_range(1.24,1.62),.128,.528),STONE,rot)
