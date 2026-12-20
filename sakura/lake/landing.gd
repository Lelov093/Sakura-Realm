## Hanamachi II. Reuse the arch, placement, masonry and timber frame intact.
extends "pier.gd"
const COPPER=Color("bd7740")
const SUN=Color("f1ba65")
const LARCH=Color("9b4231")
const CHESTNUT=Color("602935")
const INDIGO=Color("233053")
var wood_basis=Basis.IDENTITY
var wood_offset=Vector2.ZERO
var on_board=false


# Board-local coordinates keep grain aligned on the skewed pier and braces.
func tri(a:Vector3,b:Vector3,c:Vector3,color:Color):
	var norm=(b-a).cross(c-a)
	if norm.length_squared()<1e-16:return
	st.set_normal((pose.basis*norm).normalized())
	st.set_color(color.srgb_to_linear())
	var v=wood_basis.y if absf(norm.dot(wood_basis.y))<absf(norm.dot(wood_basis.z)) else wood_basis.z
	for p in [c,b,a]:
		var uv=Vector2(p.x,p.z+p.y) if absf(norm.z)<absf(norm.y) else Vector2(p.x,p.y)
		if on_board:uv=Vector2(p.dot(wood_basis.x),p.dot(v))+wood_offset
		st.set_uv(uv)
		st.add_vertex(pose*p)

# Spring IV's chamfers with the landing's explicit material selection.
func box(p:Vector3,d:Vector3,color:Color,rot:=Basis.IDENTITY):
	d=d.abs()
	var ax=d.max_axis_index()
	var flow=rot[ax]
	wood_basis=Basis(flow,rot[(ax+1)%3],rot[(ax+2)%3])
	wood_offset=Vector2(3.1*p.y+5.7*p.z,2.13*p.x+p.z*.82)
	on_board=true
	var scale=d.min_axis_index()
	var width=d[scale]
	if width<.042 or d.length()<.21 or (width<.075 and d.length()<.67):
		super.box(p,d,color,rot)
	else:
		var tint=color*rng.randf_range(.948,1.043)
		tint.a=1.
		var h=d*.5
		var b=minf(width*.153,.019)
		var t=h-Vector3.ONE*b
		for i in 3:
			var j=(i+1)%3
			var k=(i+2)%3
			for u in [-1.,1.]:
				var mid=p+rot[i]*h[i]*u
				var v=rot[j]*t[j]
				var w=rot[k]*t[k]*u
				quad(mid-v-w,mid+v-w,mid+v+w,mid-v+w,tint)
				for s in [-1.,1.]:
					var a=mid+v*s
					var z=a+b*(rot[j]*s-rot[i]*u)
					quad(a-w*s,z-w*s,z+w*s,a+w*s,tint)
		for i in [-1.,1.]:
			for j in [-1.,1.]:
				for k in [-1.,1.]:
					var a=p+rot*(t*Vector3(i,j,k))
					var x=a+rot.x*b*i
					var y=a+rot.y*b*j
					var z=a+rot.z*b*k
					if i*j*k>0:tri(x,y,z,tint)
					else:tri(x,z,y,tint)
	on_board=false

func stud(p:Vector3,n:Vector3,r:float):
	tube(p,p+n*.017,r,COPPER,10,r*.87)
	tube(p+n*.017,p+n*.026,r*.87,SUN,10,.0003)

func seal(p:Vector3,n:Vector3,r:float,gilded:bool):
	var before=pose
	pose=pose*Transform3D(Basis(Y,atan2(n.x,n.z)),p)
	surface(1)
	tube(-Z*.114,Vector3.ZERO,r,INDIGO,14)
	for j in 16:
		var a=j*TAU/16.
		var b=(j+1)*TAU/16.
		tri(Vector3.ZERO,Vector3(cos(a),sin(a),0)*r,Vector3(cos(b),sin(b),0)*r,CAP)
	if gilded:surface(2)
	hoop(Z*.006,r*.89,r*.097,SUN if gilded else SLATE,16)
	crest(Z*.009,r*.68,SUN if gilded else EDGING)
	pose=before

func hip_roof():
	super.hip_roof()
	for side in 4:
		var cols=30 if side%2==0 else 22
		var n=[Z,X,-Z,-X][side]
		var rot=Basis(Y,PI*.5*side)
		for i in cols:
			var u=2.*i/cols-1.
			var p=tile_point(side,u,1.)+n*.021
			var q=tile_point(side,u+2./cols,1.)+n*.021
			var major=i==0 or i==cols/2
			var lip=p+n*.087
			if i==0:lip+=Y*.083-rot.x*.112
			seal(lip,n,.108 if not i else .071,major)
			surface(0)
			# Inlaid pale plaster, copper reveal and dark fascia following each slope.
			quad(p-Y*.067,q-Y*.067,q-Y*.135,p-Y*.135,CREAM)
			tube(p-Y*.146,q-Y*.146,.018,EDGE,8)
			quad(p-Y*.162,q-Y*.162,q-Y*.227,p-Y*.227,CHESTNUT)
			if i%2==1 and absf(u+1./cols)>.21:
				var end=(p+q)*.5-Y*.268-n*.095
				box(end-n*.215,Vector3(.114,.109,.46),LARCH,rot)
				surface(2)
				box(end+n*.016,Vector3(.081,.056,.017),COPPER,rot)
		# Petals caught in small drifts between the actual curved rows of tiles.
		surface(4)
		for row in [3,4,8,cols-10,cols-6,cols-5,cols-3]:
			for j in 20:
				var u=2.*(row+rng.randf_range(.23,.78))/cols-1.
				var v=.79+.188*sqrt(rng.randf())
				var p=tile_point(side,u,v)+Y*rng.randf_range(.017,.029)
				var a=(tile_point(side,u+.002,v)-tile_point(side,u-.002,v)).normalized()
				var b=(tile_point(side,u,v+.002)-tile_point(side,u,v-.002)).normalized()
				var th=rng.randf()*TAU
				var l=.061*(a*cos(th)+b*sin(th))
				var w=.035*(b*cos(th)-a*sin(th))
				var tint=Color("ff83a6").lerp(Color("fff1df"),rng.randf())
				for s in [-1.,1.]:
					quad(p-l,p+w*s+Y*.009,p+l+w*.48*s+Y*.012,p+l*.72,tint)
	# Stacked ridge, clay seams and two low bronze ridge-end fittings.
	for j in range(-10,11):
		surface(1)
		box(Vector3(j*.102,4.134,0),Vector3(.097,.199,.337),RIDGE)
	for side in [-1.,1.]:
		surface(2)
		var top=Vector3(side*1.145,4.218,0)
		box(top,Vector3(.175,.239,.341),COPPER)
		turned(top,[Vector2(.099,.118),Vector2(.07,.173),Vector2(.085,.19),Vector2(0,.292)],SUN,12)
		seal(top-Z*.179,-Z,.077,true)

func bracket(p:Vector3,side:float):
	# Cantilever and stacked blocks. Keep the sightlines below the tie open.
	var n=Z*signf(p.z)
	for j in 3:
		surface(0)
		var q=p+Y*(2.258+j*.133)+n*(.105*j)
		box(q,Vector3(.43+.23*j,.126,.341+j*.108),LARCH if j!=1 else CHESTNUT)
		surface(2)
		box(q+n*(.17+j*.054),Vector3(.154,.063,.024),COPPER)
	surface(0)
	box(p+Y*2.577+n*.253,Vector3(.166,.151,1.13),LARCH)
	surface(2)
	box(p+Y*2.577+n*.821,Vector3(.139,.109,.027),SUN)
	for h in [.05,.234,2.187]:
		box(p+Y*h,Vector3(.247,.026,.247),SUN)
	for dir in [n,X*side]:
		seal(p+Y*.145+dir*.128,dir,.071,true)
		stud(p+Y*2.138+dir*.098,dir,.036)

func shelter():
	super.shelter()
	for side in [-1.,1.]:
		for z in [-1.484,1.484]:bracket(Vector3(side*2.27,0,z),side)
		# Slim finished rails, alternating wood and bronze fixings.
		var rail=X*side*2.27
		surface(0,2)
		box(rail+Y*.886,Vector3(.153,.065,3.08),CHESTNUT)
		tube(rail+Y*.918-Z*1.49,rail+Y*.918+Z*1.49,.024,PLANK)
		surface(2)
		for j in range(-4,5):
			var key=rail+Z*.31*j
			box(key+Y*.731,Vector3(.066,.061,.067),COPPER)
			stud(key+Y*.806-X*.059*side,-X*side,.021)
		# Broad tie with a shallow curved lower edge and a carved flowering twig.
		var bar=Z*side*1.71
		surface(0)
		box(bar+Y*2.512,Vector3(4.24,.215,.153),CHESTNUT)
		for i in range(-16,16):
			var x=.127*i
			var a=bar+Vector3(x,2.396-.177*exp(-x*x*3.),side*.084)
			var b=bar+Vector3(x+.127,2.396-.177*exp(-pow(x+.127,2.)*3.),side*.084)
			quad(a,b,Vector3(b.x,2.61,b.z),Vector3(a.x,2.61,a.z),LARCH)
			tube(a,b,.02,PLANK,7)
		var c=bar+Y*2.373+Z*side*.153
		seal(c,Z*side,.131,true)
		surface(2)
		for s in [-1.,1.]:
			var at=bar+Vector3(.145*s,2.365,side*.093)
			for j in 7:
				var to=at+Vector3(s*.131,.024*cos(1.39*j)+.015,0.)
				tube(at,to,.011,SUN,7)
				tube(at,at+Vector3(s*.089,.057*(1. if j%2==0 else -1.),0),.024,BRASS,8,.001)
				at=to
	# Rounded bench rail, a fitted apron and a small open lattice below the back.
	surface(0)
	box(Vector3(0,.376,-.046),Vector3(3.064,.121,.081),CHESTNUT)
	box(Vector3(0,1.063,.556),Vector3(3.18,.075,.116),OAK)
	for i in range(-8,8):
		var p=Vector3(.179*i,.541,.465)
		var q=p+Vector3(.0895,.155,.026)
		beam(p,q,.023,.025,PLANK)
		beam(q,p+X*.179,.023,.025,PLANK)
	for side in [-1.,1.]:
		var p=Vector3(side*1.423,.524,.209)
		box(p+Y*.111,Vector3(.068,.226,.076),OAK)
		box(p+Y*.241+Z*.04,Vector3(.102,.067,.68),LARCH)
	surface(2)
	for x in [-1.23,0.,1.23]:
		for h in [.767,.951]:
			stud(Vector3(x,h,.478+(h-.767)*.18),-Z,.019)
		box(Vector3(x,.06,.02),Vector3(.135,.082,.142),COPPER)
		stud(Vector3(x,.379,-.088),-Z,.024)

func platform():
	super.platform()
	# Aged bronze straps and staggered board pins. The jetty is aligned
	# with the old pier, independently of the local pavilion grain.
	for s in [-1.,1.]:
		var a=Vector3(s*2.775,-.164,-2.009)
		surface(2)
		box(a,Vector3(.178,.214,.036),COPPER)
		for u in [-1.,1.]:stud(a-Z*.023+X*u*.049,-Z,.024)
		surface(0)
		box(Vector3(s*1.715,-.107,-2.012),Vector3(2.498,.061,.079),PLANK)
		beam(a-X*s*.482+Z*.171,a+Z*.171-Y*.51,.119,.122,OAK)
	for row in 20:
		surface(2)
		for x in [-2.827,2.827]:
			stud(Vector3(x,-.016,-1.9+row*.2),Y,.017)
	pose=Transform3D(Basis(Y,-.594),Vector3(.375,0,-2.02))
	for s in [-1.,1.]:
		surface(0)
		box(Vector3(s*.813,-.642,-6.006),Vector3(.117,.103,9.046),CHESTNUT)
		surface(2)
		for row in range(6,42):
			stud(Vector3(.736*s,-.556,-.125-row*.25),Y,.014)
		for j in 4:
			var z=-1.88-2.78*j
			var a=Vector3(s*.87,-.63,z)
			box(a,Vector3(.039,.153,.158),CAP)
			stud(a+X*s*.019,X*s,.034)
	for p in [Vector3(-.68,-.54,-10.22),Vector3(.68,-.54,-6.13)]:
		surface(2)
		turned(p,[Vector2(.147,.42),Vector2(.15,.445),Vector2(.125,.465),Vector2(.001,.47)],Color("785140"))
		for j in 8:
			var n=Vector3(cos(j*PI/4.),0,sin(j*PI/4.))
			stud(p+Y*.379+n*.142,n,.018)
		surface(6)
		# Helical hemp over the old ferrule, including three twisted strands.
		for j in 140:
			var a=TAU*j/35.
			var b=TAU*(j+1)/35.
			for k in 3:
				tube(p+lash(a,k),p+lash(b,k),.012,[Color("c6945c"),Color("9f6b41"),Color("825133")][k],5)
	# Coiled line next to the end cleat, well clear of the walking line.
	var at=Vector3(-.462,-.516,-9.53)
	for j in 300:
		var a=j*TAU/100.
		var b=(j+1)*TAU/100.
		for k in 3:
			var hemp=[Color("d6a56b"),Color("b07c51"),Color("946542")][k]
			tube(at+coil(a,k),at+coil(b,k),.012,hemp,5)
	pose=Transform3D.IDENTITY
	surface(4)
	for p in [Vector3(-2.57,0,-1.737),Vector3(2.229,0,-1.736),Vector3(.768,.52,.181),Vector3(-1.29,0,-.184)]:
		bank(p,.237,.165,.31,22)

func coil(a:float,k:int)->Vector3:
	var twist=a*13.+k*TAU/3.
	var r=.111+.0092*a+.011*cos(twist)
	return Vector3(r*cos(a),.011*sin(twist),r*1.19*sin(a))

func lash(a:float,k:int)->Vector3:
	var twist=6.*a+TAU*k/3.
	var r=.172+.009*cos(twist)
	return Vector3(r*cos(a),.057+.0069*a+.009*sin(twist),r*sin(a))

func paper_lantern(side:float):
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface(2)
	tube(Vector3.ZERO,-Y*.246,.013,BRASS)
	hoop(-Y*.128,.063,.012,SUN,16)
	var p=-Y*.509
	for y in [-.29,.25]:
		turned(p+Y*y,[Vector2(0.,0),Vector2(.157,0),Vector2(.161,.054),Vector2(.003,.054)],OAK)
	surface(3)
	var form=[]
	for i in 19:
		var t=i/18.
		form.append(Vector2(.133+.142*pow(maxf(0.,sin(PI*t)),.659),-.26+.52*t))
	turned(p,form,Color("ffdfb9"),42)
	surface(0)
	for i in 14:
		var dir=Vector3(cos(TAU*i/14.),0,sin(TAU*i/14.))
		for j in 18:
			var a=form[j]
			var b=form[j+1]
			tube(p+dir*(a.x+.003)+Y*a.y,p+dir*(b.x+.003)+Y*b.y,.007,CHESTNUT,6)
	surface(2)
	for y in [-.276,.298]:
		turned(p+Y*y,[Vector2(.163,-.009),Vector2(.166,.014)],SUN)
	turned(p+Y*.303,[Vector2(.16,0),Vector2(.078,.033),Vector2(.051,.05)],COPPER)
	surface(2)
	turned(p-Y*.303,[Vector2(.16,.009),Vector2(.16,.024)],BRASS)
	tube(p-Y*.294,p-Y*.39,.012,BRASS)
	turned(p-Y*.391,[Vector2(.025,0),Vector2(.03,.041),Vector2(.023,.054)],BRASS)
	surface(0)
	for j in 15:
		var d=Vector3(cos(j*2.4),0,sin(j*2.4))
		tube(p-Y*.39+d*.012,p-Y*(.554+.011*cos(j*3.))+d*.052,.008,VERMILION if j%3 else WINE,5)
	surface(2)
	turned(p-Y*.409,[Vector2(.03,-.012),Vector2(.026,.021)],SUN)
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
		lights[i].light_energy=night*3.2
