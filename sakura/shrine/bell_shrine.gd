## Single bell shrine. All geometry in metres, in the original shrine's local frame.
extends "joinery.gd"

const SITE=Vector3(14.28,.08,4.18)
const YAW=.105
const SCALE=.821
const DOOR=.85
const RED=Color("d54a30")
const LAC=Color("862732")
const GOLD=Color("f0b458")
const DARK_TILE=Color("283154")
const EBONY=Color("4a2131")
const CREAM=Color("ffdfbc")
const WINDOW=Vector3(-1.35,2.094,1.924)
const Z=Vector3.BACK
const X=Vector3.RIGHT
const Y=Vector3.UP
var lamp:ShaderMaterial

# Swept hip with a continuous bell-shaped karahafu over the entrance.
func roof(u:float,t:float,side:float):
	var x=(2.58+1.34*t)*u
	var flare=pow(absf(u),4.)
	var g=exp(-pow(absf((x-DOOR)/.99),2.15))*smoothstep(.36,1.1,t) if side>0 else 0.
	var eave=5.77-3.91*t+1.89*t*t+flare*(.145+.39*t)
	return Vector3(x,eave+.845*g,side*(3.09*t+.25*g))

# Tubular mouldings, roll tiles and brass rings; the basis is local to the run.
func tube(p:Vector3,q:Vector3,r:float,c:Color,n:=9,end:=-1.):
	var axis=(q-p).normalized()
	var a=axis.cross(Y if absf(axis.y)<.94 else X).normalized()
	var b=axis.cross(a)
	for i in n:
		var v=a*cos(TAU*i/n)+b*sin(TAU*i/n)
		var w=a*cos(TAU*(i+1)/n)+b*sin(TAU*(i+1)/n)
		var h=r if end<0 else end
		quad(p+r*v,p+r*w,q+h*w,q+h*v,c)

func hoop(o:Vector3,r:float,g:float,c:Color,segments:=48):
	for i in segments:
		var a=TAU*i/segments
		var b=TAU*(i+1)/segments
		var u=cos(a)*X+sin(a)*Y
		var v=cos(b)*X+sin(b)*Y
		for j in 12:
			var t=j*TAU/12.
			var f=(j+1)*TAU/12.
			var p=o+Z*g*sin(t)
			var q=o+Z*g*sin(f)
			quad(p+u*(r+g*cos(t)),p+v*(r+g*cos(t)),q+v*(r+g*cos(f)),q+u*(r+g*cos(f)),c)

func crest(o:Vector3,r:float,c:Color):
	for i in 5:
		var a=TAU*i/5.
		var v=Vector3(sin(a),cos(a),0)*r
		var w=Z.cross(v)
		var k=o+v*.54+Z*r*.14
		var rim=[o,o+v*.45-w*.29,o+v*.82-w*.28,o+v-w*.11,o+v*.85,o+v+w*.11,o+v*.82+w*.28,o+v*.45+w*.29]
		for j in 8:tri(k,rim[j],rim[(j+1)%8],c)
	tube(o,o+Z*r*.2,r*.16,GOLD)

func tiles():
	const COLS=44
	for side in [-1.,1.]:
		for k in COLS:
			var u=2.*k/COLS-1.
			var v=2.*(k+1)/COLS-1.
			for row in 14:
				var a=row/14.
				var b=(row+1)/14.
				var p=roof(u,a,side)
				var q=roof(u,b,side)
				var r=roof(v,b,side)
				var s=roof(v,a,side)
				var clay=RIDGE.lerp(SLATE,rng.randf_range(.05,.54))
				if side>0:quad(p,q,r,s,clay)
				else:quad(p,s,r,q,clay)
				beam(q+Y*.004,r+Y*.004,.016,.024,DARK_TILE)
				tube(p+Y*.019,q+Y*.019,.042,SLATE,8,.051)
				if row==13:
					var lip=q+Z*.047*side
					tube(q,lip,.075,DARK_TILE,12)
					tri(lip+Y*.054,lip-X*.05-Y*.033,lip+X*.05-Y*.033,SLATE)
					beam(q-Y*.056,r-Y*.056,.17,.147,DARK_TILE)
					beam(q-Y*.185,r-Y*.185,.124,.127,CREAM)
					beam(q-Y*.265,r-Y*.265,.044,.14,GOLD)
					beam(q-Y*.36,r-Y*.36,.149,.14,LAC)
					beam(q-Y*.402,r-Y*.402,.039,.156,RED)
					var foot=Vector3(q.x,3.215,2.77*side)
					var other=Vector3(r.x,3.215,2.77*side)
					var rise=smoothstep(1.19,2.137,absf(foot.x-DOOR))
					var rise_b=smoothstep(1.19,2.137,absf(other.x-DOOR))
					quad(foot+Y*rise*(q.y-3.61),other+Y*rise_b*(r.y-3.61),r-Y*.16,q-Y*.16,EBONY)
					if k%2==0:
						var beam_end=(q+r)*.5-Y*.34-Z*.14*side
						beam(beam_end,Vector3(clampf(beam_end.x,-2.64,2.64),3.35,side*1.92),.118,.12,RED)
						box(beam_end,Vector3(.102,.081,.045),GILT)
		for i in 20:
			var p=roof(side,i/20.,1.)
			var q=roof(side,(i+1)/20.,1.)
			for sign_z in [-1.,1.]:
				var a=p*Vector3(1,1,sign_z)
				var b=q*Vector3(1,1,sign_z)
				tube(a,b,.107,SLATE,12)
				beam(a-Y*.127,b-Y*.127,.159,.161,CREAM)
				beam(a-Y*.24,b-Y*.24,.114,.16,LAC)
				quad(a,b,Vector3(side*2.58,3.32,b.z),Vector3(side*2.58,3.32,a.z),LAC)
				if i%2==0:beam(a-Y*.32,Vector3(2.65*side,3.32,a.z*.78),.104,.11,RED)
			var start=roof(side*i/20.,0.,1.)
			var end=roof(side*(i+1)/20.,0.,1.)
			beam(start+Y*.091,end+Y*.091,.238,.31,DARK_TILE)
			tube(start+Y*.21,end+Y*.21,.096,SLATE)
		var tip=roof(side,0.,1.)+Y*.205
		box(tip,Vector3(.22,.32,.35),GOLD)
		turned(tip,[Vector2(.16,.1),Vector2(.112,.238),Vector2(.064,.26),Vector2(.094,.33),Vector2(0,.452)],GOLD)
		for j in range(-5,6):
			var z=j*.423
			var y=5.7-absf(z)*.912
			beam(Vector3(side*2.635,3.31,z),Vector3(side*(2.585+absf(z)*.42),y,z),.122,.084,RED)
		for i in 3:
			var q=Vector3((2.57+.18*i)*side,3.13+.112*i,2.23)
			box(q,Vector3(.486+i*.131,.125,.391),RED if i!=1 else LAC)
			box(q+Z*.2,Vector3(.258,.091,.027),GILT)
	for k in range(-6,7):
		var x=.474*k
		var a=Vector3(x,3.31,2.848)
		box(a,Vector3(.28,.114,.477),RED)
		box(a+Z*.253,Vector3(.171,.065,.022),GILT)
		box(a-Y*.101-Z*.156,Vector3(.19,.093,.411),CYPRESS)
	# Inset pediment and sakura mon.
	var med=Vector3(DOOR,3.715,3.133)
	crest(med,.236,GOLD)
	for side in [-1.,1.]:
		var p=med+X*.15*side-Y*.04
		for j in 5:
			var q=p+Vector3(.092*side,.019*sin(j*1.34),-.024)
			tube(p,q,.012,GOLD,6)
			tube(p,p+Vector3(side*.075,.065*(1.-2.*(j%2)),0),.023,GOLD,6,.001)
			p=q
	crest(roof(DOOR/3.92,1.,1.)+Z*.114,.12,GOLD)

func plinth():
	box(Vector3(0,-.36,0),Vector3(5.94,1.51,5.13),Color("594d6c"))
	for i in 11:
		box(Vector3(-2.76+.55*i,.295,2.56),Vector3(.54,.37,.32),STONE)
	for i in 27:
		box(Vector3(0,.595,i*.201-2.59),Vector3(6.13,.196,.198),CYPRESS)
	box(Vector3(0,.564,2.715),Vector3(6.18,.235,.17),LAC)
	for j in 5:
		var z=4.105-j*.305
		var h=.132*j
		var w=2.03-.052*j
		box(Vector3(DOOR,h-.17,z),Vector3(w,.52,.346),Color("73677b"))
		box(Vector3(DOOR,h+.081,z),Vector3(w+.046,.089,.377),Color("b5a1a1"))
		bank(Vector3(DOOR,h+.131,z),w*.5,.154,0,32)
	for side in [-1.,1.]:
		var x=DOOR+side*1.016
		beam(Vector3(x,.852,4.181),Vector3(x,1.5,2.58),.098,.116,RED)
		beam(Vector3(x,.43,4.181),Vector3(x,1.08,2.58),.065,.082,RED)
		for j in 4:
			var p=Vector3(x,.53+j*.212,4.135-j*.496)
			post(p,j%3==0)
		for j in 5:post(Vector3(side*2.94,1.112,2.64-j*1.3),j%4==0)
		if side<0:post(Vector3(-1.54,1.112,2.64),false)
		for y in [.935,1.152,1.41]:
			var w=.099 if y>1.29 else .065
			box(Vector3(side*2.94,y,0),Vector3(w,w,5.36),RED)
			beam(Vector3(side*2.94,y,2.64),Vector3(x,y,2.64),w,w,RED)
			if side>0:box(Vector3(0,y,-2.57),Vector3(5.93,w,w),RED)

func post(p:Vector3,cap:bool):
	box(p,Vector3(.125,.891,.125),RED)
	for dy in [-.393,.357]:
		box(p+Y*dy,Vector3(.154,.076,.154),GOLD if cap else LAC)
	if cap:
		turned(p+Y*.432,[Vector2(.111,0),Vector2(.094,.046),Vector2(.061,.067),Vector2(.086,.122),Vector2(.071,.163),Vector2(0,.227)],GOLD,14)

func lattice():
	hoop(WINDOW,.924,.076,CYPRESS,64)
	hoop(WINDOW+Z*.036,.851,.019,GOLD,64)
	for i in range(-3,4):
		var t=.222*i
		var h=sqrt(.862*.862-t*t)
		var p=WINDOW+Z*.009
		box(p+X*t,Vector3(.026,2*h,.031),CYPRESS)
		box(p+Y*t,Vector3(2*h,.027,.024),CYPRESS)
	# Branch silhouette on the lit paper, with sculpted blossoms.
	var limbs=[
		[Vector2(-.54,-.69),Vector2(-.3,-.47),Vector2(-.19,-.21),Vector2(.15,-.09),Vector2(.31,.16),Vector2(.55,.24),Vector2(.72,.44)],
		[Vector2(-.23,-.28),Vector2(-.44,-.054),Vector2(-.42,.22),Vector2(-.52,.47)],
		[Vector2(.19,-.03),Vector2(.067,.24),Vector2(.096,.48),Vector2(-.055,.66)],
		[Vector2(.35,.17),Vector2(.35,.38),Vector2(.48,.57)]]
	for pts in limbs:
		for i in range(1,pts.size()):
			var a=WINDOW+Vector3(pts[i-1].x,pts[i-1].y,.069)
			var b=WINDOW+Vector3(pts[i].x,pts[i].y,.069)
			var r=(.081 if pts.size()>5 else .031)*(1.-float(i)/pts.size())
			tube(a,b,r,EBONY,8,r*.77)
			var q=b+Vector3(-.125 if i%2 else .089,.064,.013)
			q=WINDOW+(q-WINDOW).limit_length(.793)
			tube(b,q,.018,EBONY,6,.007)
			for j in 3:
				crest(q+Vector3(.053*cos(j*2.4),.054*sin(j*2.4),.011*j),rng.randf_range(.038,.074),Color("ff789a") if j!=1 else Color("ffe2ce"))

func fixture(side:float):
	var p=Vector3(DOOR+side*1.062,2.727,2.781)
	tube(p+Y*.24,p+Y*.67,.018,GOLD)
	for j in [-1.,1.]:
		turned(p+Y*.267*j,[Vector2(.132,-.042),Vector2(.149,0),Vector2(.128,.035)],GOLD,24)
	for i in 14:
		var v=Vector3(cos(TAU*i/14.),0,sin(TAU*i/14.))
		for j in range(-6,6):
			var a=j*.186
			var b=a+.186
			tube(p+v*.294*cos(a)+Y*.296*sin(a),p+v*.294*cos(b)+Y*.296*sin(b),.006,LAC,5)
	turned(p-Y*.316,[Vector2(.051,-.22),Vector2(.024,-.08),Vector2(.049,-.044),Vector2(.024,0)],RED)
	for j in 11:
		var a=j*2.4
		tube(p-Y*.407,p+Vector3(.05*cos(a),-.569,.05*sin(a)),.008,RED,5)
	var light=OmniLight3D.new()
	light.position=pose*p
	light.omni_range=2.43
	light.light_color=Color("ff9751")
	add_child(light)
	lights.append(light)

func chime():
	var o=Vector3(DOOR,2.83,2.85)
	tube(o,o+Y*.53,.025,GOLD)
	turned(o,[Vector2(.181,-.143),Vector2(.18,-.093),Vector2(.146,.005),Vector2(.128,.094),Vector2(.054,.167),Vector2(.011,.182)],GOLD,36)
	for dy in [-.122,-.042,.114]:
		var w=.186 if dy<-.06 else (.164 if dy<0 else .127)
		turned(o+Y*dy,[Vector2(w,-.014),Vector2(w+.011,0),Vector2(w,.016)],METAL,32)
	crest(o+Z*.15+Y*.023,.048,EBONY)
	for j in 3:
		var prev=o
		for i in 100:
			var a=i*.29+j*TAU/3.
			var p=o+Vector3(.038*cos(a),-i*.0148,.038*sin(a)-.09+.11*i/100.)
			if i:
				var w=(p-prev).normalized()*.0036
				tube(prev-w,p+w,.039,CREAM if j==1 else RED,10)
			prev=p
	var knot=o-1.48*Y+Z*.02
	turned(knot,[Vector2(.065,-.09),Vector2(.1,-.038),Vector2(.082,.027),Vector2(.04,.062)],GOLD,16)
	for j in 28:
		tube(knot-Y*.058,knot+Vector3(.117*cos(2.4*j),rng.randf_range(-.419,-.365),.117*sin(2.4*j)),.014,GOLD if j%3 else CREAM,6)

func facade():
	box(Vector3(0,1.99,0),Vector3(5.14,2.56,3.71),EBONY)
	box(Vector3(-1.36,2.02,1.874),Vector3(2.21,2.34,.052),CREAM)
	box(Vector3(2.12,2.02,1.874),Vector3(.664,2.34,.052),CREAM)
	lattice()
	for side in [-1.,1.]:
		for j in 9:
			box(Vector3(DOOR+side*(.047+j*.094),1.94,1.924),Vector3(.091,2.38,.123),LAC.lerp(CYPRESS,rng.randf_range(.05,.61)))
		for x in [.041,.802]:
			box(Vector3(DOOR+side*x,1.94,1.994),Vector3(.078,2.376,.061),LAC)
		for y in [1.04,1.853,2.697,3.049]:
			var p=Vector3(DOOR+side*.779,y,2.042)
			box(p,Vector3(.168,.142,.037),GOLD)
			box(p-side*X*.145,Vector3(.171,.064,.037),GOLD)
			crest(p+Z*.024,.061,CYPRESS)
		var ring=Vector3(DOOR+side*.169,1.914,2.075)
		crest(ring+Y*.075-Z*.063,.113,GOLD)
		hoop(ring,.091,.016,GOLD,24)
		for z in [-2.03,2.03]:
			var xs=[-2.51,-.13,1.83,2.51] if z>0 else [-2.51,0.,2.51]
			for x in xs:
				if side<0:continue
				var p=Vector3(x,0,z)
				turned(p,[Vector2(.16,.68),Vector2(.119,.97),Vector2(.108,3.03),Vector2(.147,3.235)],RED,16)
				for y in [.76,.94,2.99,3.14]:
					box(p+Y*y,Vector3(.247,.059,.249),GOLD if y<.8 or y>3.1 else LAC)
				for j in 3:
					box(p+Y*(3.16+j*.102),Vector3(.322+.176*j,.095,.35+.2*j),LAC if j==1 else RED)
			if z>0:box(Vector3(side*2.56,3.234,0),Vector3(.19,.21,5.27),RED)
		box(Vector3(side*2.592,2.02,0),Vector3(.042,2.29,3.617),CYPRESS)
		for k in range(-8,9):
			box(Vector3(side*2.64,2.02,k*.211),Vector3(.057,2.32,.044),RED)
		for y in [1.01,1.27,2.743,3.026]:
			box(Vector3(side*2.672,y,0),Vector3(.068,.083,3.72),LAC)
		for z in [-1.36,0.,1.36]:
			box(Vector3(side*2.681,2.,z),Vector3(.101,2.62,.114),RED)
		fixture(side)
	for z in [-2.23,2.23]:
		box(Vector3(0,3.21,z),Vector3(5.93,.228,.203),RED)
		box(Vector3(0,3.13,z),Vector3(5.76,.048,.224),GILT)
		for i in range(-6,7):
			box(Vector3(.466*i,3.387,z),Vector3(.193,.151,.893),CYPRESS)
			box(Vector3(.466*i,3.387,z+.45*signf(z)),Vector3(.153,.103,.032),GOLD)
	chime()
	# Wind bell under the outer upturned eave.
	var bell=Vector3(3.23,3.,2.8)
	tube(bell,bell+Y*.67,.009,GOLD)
	turned(bell,[Vector2(.115,-.09),Vector2(.095,.03),Vector2(.041,.097),Vector2(.01,.106)],SLATE)
	tube(bell,bell-Y*.189,.007,GOLD)
	for i in 9:
		var a=bell+Vector3(.058*sin(.53*i),-.18-i*.048,.032*i)
		var b=bell+Vector3(.058*sin(.53*(i+1)),-.228-i*.048,.032*(i+1))
		quad(a-X*.046,b-X*.046,b+X*.046,a+X*.046,Color("ff94a1"))

func finish_mesh(label:String,material:ShaderMaterial):
	st.set_material(material)
	st.index()
	var part=MeshInstance3D.new()
	part.name=label
	part.mesh=st.commit()
	add_child(part)
	st=null

func setup(land):
	rng.seed=981
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	pose=Transform3D(Basis(Y,YAW).scaled_local(Vector3.ONE*SCALE),SITE)
	sites.append(Vector3(SITE.x,SITE.z,SCALE))
	plinth()
	facade()
	tiles()
	confetti()
	for k in 68:
		var u=rng.randf_range(-.91,.91)
		var p=roof(u,rng.randf_range(.805,.958),1.)
		bank(p+Y*.064,.14,.081,0.,rng.randi_range(3,9))
	bank(Vector3(-1.29,.694,2.393),1.381,.24,0.,114)
	var frame=pose
	var start=pose*Vector3(DOOR,0,4.29)
	pose=Transform3D.IDENTITY
	for i in 24:
		var z=start.z+.204+i*.424
		var f=smoothstep(0.,9.,float(i))
		var x=lerpf(start.x+.051*i,land.path_x(z),f)
		var p=Vector3(x,land.ground(x,z)+.021,z)
		var w=rng.randf_range(1.6,1.91)
		var yaw=lerpf(YAW,.37,f)+rng.randf_range(-.058,.058)
		box(p,Vector3(w,.132,.381),STONE,Basis(Y,yaw))
		bank(p+Y*.069,w*.5,.172,yaw,34)
	var mat=ShaderMaterial.new()
	mat.shader=shader_from("carpentry")
	mat.set_shader_parameter("grain",land.grain)
	finish_mesh("Cypress and fired clay",mat)
	pose=frame
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 80:
		var a=TAU*i/80.
		var b=TAU*(i+1)/80.
		var o=WINDOW-Z*.012
		tri(o,o+.907*(X*cos(a)+Y*sin(a)),o+.907*(X*cos(b)+Y*sin(b)),Color.WHITE)
	for side in [-1.,1.]:
		var profile=[]
		for i in range(-9,10):
			profile.append(Vector2(.291*cos(i*.126),.295*sin(i*.126)))
		turned(Vector3(DOOR+side*1.062,2.727,2.781),profile,Color.RED,48)
	lamp=ShaderMaterial.new()
	lamp.shader=shader_from("lantern")
	finish_mesh("Washi",lamp)
	pose=Transform3D.IDENTITY

func animate(t,night):
	lamp.set_shader_parameter("evening",night)
	for light in lights:light.light_energy=.246+night*(2.47+.044*sin(t*2.1))
