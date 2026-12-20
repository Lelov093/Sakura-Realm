## Spring IV: retain the building footprint, add chamfered carpentry and fired-clay end caps.
extends "bell_shrine.gd"

var board_axis=0.
var die=-1.

func surface_id(c:Color):
	if die>=0.:return die
	if c==GOLD or c==GILT or c==METAL:return 2.
	if c.r>c.b*1.34 and c.g>.53 and c.b<.49:return 2.
	if c.b>c.r*1.37 and c.r<.47:return 1.
	if c.r>.89 and c.g>.722 and c.b<.81:return 3.
	if c.r>.79 and c.b>.49:return 4.
	if c.b>c.r*.8 and c.g>.24:return 5.
	return 0.

func tri(a:Vector3,b:Vector3,c:Vector3,color:Color):
	st.set_uv2(Vector2(surface_id(color),board_axis))
	super.tri(a,b,c,color)

# Real bevels catch a thin highlight on the rails, posts, panels and step edges.
func box(p:Vector3,d:Vector3,color:Color,rot:=Basis.IDENTITY):
	d=d.abs()
	var scale=d.min_axis_index()
	var width=d[scale]
	board_axis=1. if d.y>maxf(d.x,d.z) else 0.
	die=surface_id(color)
	if width<.042 or d.length()<.21 or (width<.075 and d.length()<.67):
		super.box(p,d,color,rot)
	else:
		var tint=color*rng.randf_range(.948,1.043)
		tint.a=1.
		var h=d*.5
		var b=minf(width*.136,.017)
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
	die=-1.
	board_axis=0.

func tiles():
	super.tiles()
	var save=rng.state
	# Overlapping tile lips and circular emblems follow the actual curved eaves.
	die=1.
	for i in 45:
		var u=i/22.-1.
		var end=roof(u,1.,1.)+Z*.066+Y*.015
		tube(end-Z*.079,end,.073,DARK_TILE,16)
		for j in 16:
			var a=j*TAU/16.
			var b=(j+1)*TAU/16.
			var v=X*cos(a)+Y*sin(a)
			var w=X*cos(b)+Y*sin(b)
			tri(end,end+v*.071,end+w*.071,RIDGE)
			quad(end+v*.071,end+w*.071,end+w*.054+Z*.012,end+v*.054+Z*.012,SLATE)
		crest(end+Z*.004,.042,SLATE)
		if i==44:continue
		for j in 7:
			var t=.137*(j+1)
			var q=roof(u+.011,t,1.)+Y*.015
			var r=roof(u+1./22.-.011,t,1.)+Y*.015
			quad(q-Z*.041+Y*.011,q+Z*.009,r+Z*.009,r-Z*.041+Y*.011,SLATE)
	die=-1.
	# Projecting rafters and gilt end-grain below the eaves.
	for i in range(-7,8):
		var x=i*.43
		var p=Vector3(x,3.137,2.665)
		box(p,Vector3(.166,.128,.327),CYPRESS)
		box(p+Z*.165,Vector3(.111,.071,.024),GILT)
	for side in [-1.,1.]:
		for i in range(-5,6):
			var a=Vector3(2.81*side,3.183,.414*i)
			box(a,Vector3(.492,.111,.174),LAC)
			box(a+X*side*.243,Vector3(.045,.086,.12),GOLD)
		# Scroll-shaped brass corner details at the base of the curved pediment.
		var corner=Vector3(DOOR+.78*side,3.43,3.073)
		for j in 12:
			var u=j/12.
			var p=corner+Vector3(side*.36*u,.091*sin(PI*u),-.028*u)
			var v=u+1./12.
			tube(p,corner+Vector3(side*.36*v,.091*sin(PI*v),-.028*v),.016,GOLD,6)
		crest(corner,.078,GILT)
	rng.state=save

func facade():
	super.facade()
	var save=rng.state
	for side in [-1.,1.]:
		var x=DOOR+side*1.062
		var o=Vector3(x,2.727,2.781)
		hoop(o+Y*.371,.053,.011,GOLD,18)
		turned(o-Y*.312,[Vector2(.05,-.042),Vector2(.065,0),Vector2(.05,.023)],GOLD)
		# Studs, inset panels and hinge pins on the double doors.
		for a in [.128,.707]:
			box(Vector3(DOOR+a*side,1.973,1.991),Vector3(.029,1.917,.023),CYPRESS)
		for y in [1.047,1.848,2.698,3.049]:
			var p=Vector3(DOOR+side*.824,y,2.069)
			turned(p,[Vector2(.026,-.078),Vector2(.029,.051),Vector2(.02,.083)],GOLD,12)
			hoop(p-X*side*.172,.023,.009,EBONY,12)
		for x1 in [.12,.48,.726]:
			for y in [1.128,2.934]:
				var p=Vector3(DOOR+side*x1,y,2.017)
				tube(p,p+Z*.021,.021,GILT,10,.014)
	# Fine cherry petals nestled in the front tile valleys.
	for i in 63:
		var u=rng.randf_range(-.92,.92)
		var t=rng.randf_range(.873,.995)
		for j in rng.randi_range(2,6):
			var a=clampf(u+.018*rng.randfn(),-.963,.963)
			var b=clampf(t+.018*rng.randfn(),.8,.99)
			var pos=roof(a,b,1.)+Y*(.031+.03*pow(absf(cos(22.*a*PI)),5.))
			var v=(roof(a+.01,b,1.)-roof(a,b,1.)).normalized()
			var w=(roof(a,b+.01,1.)-roof(a,b,1.)).normalized()
			var angle=rng.randf()*TAU
			var dir=(w*cos(angle)+v*sin(angle))*.055
			var across=(v*cos(angle)-w*sin(angle))*.032
			var tint=Color("ff729a").lerp(Color("ffe0db"),rng.randf())
			for h in [-1.,1.]:
				quad(pos-dir,pos+across*h+Y*.008,pos+dir+across*.48*h+Y*.018,pos+dir*.71,tint)
	rng.state=save
