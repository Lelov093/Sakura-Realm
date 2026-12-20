## Same terrain sampler, wind coordinates, instancing and distance tiers as the film.
## No blade geometry. Overlapping short flowers form the shaded understorey.
extends "res://sakura/field/field.gd"

const VIOLET=Color(.045,.036,.155)
const UV0=Vector2(.5,.5)

# Keep a continuous open approach to the displaced entrance.
func _batch(mesh:ArrayMesh,poses:Array[Transform3D],paint:PackedColorArray,start:float,end:float,cast:=false):
	var keep:Array[Transform3D]=[]
	var dyes=PackedColorArray()
	for i in poses.size():
		var tr=poses[i]
		var z=tr.origin.z
		if z>1.7 and z<14.6:
			var w=tr.origin.x-15.36
			if z<6.61 and w> -3.75 and w<1.85:continue
			if z>5.7:
				var span=absf(w-.15*sin((z-7.4)*.546))
				if span<1.23:continue
				tr.basis.y*=.36+.64*smoothstep(1.25,2.31,span)
		keep.append(tr)
		dyes.append(paint[i])
	super._batch(mesh,keep,dyes,start,end,cast)

func setup(land,camera,film_detail:=false):
	super.setup(land,camera,film_detail)
	# The old building footprint left a gap beside the new steps.
	var roots:Array[Transform3D]=[]
	var colours=PackedColorArray()
	for i in 164:
		var x=rng.randf_range(7.52,14.1)
		var z=rng.randf_range(.8,12.1)
		if z<6.53 and x>11.41:continue
		var p=Vector3(x,land.ground(x,z),z)
		roots.append(Transform3D(Basis(UP,TAU*rng.randf()).scaled_local(Vector3(1.,.75,1.)),p))
		colours.append(Color(.15,rng.randf(),rng.randf_range(.72,1.),.0))
	_batch(near_mesh,roots,colours,0.,0.)
	# Taller clump by the bend with a fallen sakura petal.
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var site=Vector3(12.8,land.ground(12.8,31.),31.)
	var picks=[
		[12.31,-.609,31.13,.306,.042,.731,1.,true],
		[13.078,-.661,31.09,.259,-.3,1.17,.69,false],
		[13.63,-.739,31.265,.213,-.33,.764,1.31,false],
		[11.77,-.507,30.85,.249,-.63,1.1,.73,false],
		[12.765,-.553,30.57,.182,.57,1.,.554,false],
		[11.36,-.643,30.62,.212,-.319,1.,.93,false],
		[12.126,-.971,31.57,.243,.03,1.19,.41,false],
		[12.01,-.809,31.14,.158,.37,.48,1.,false],
		[13.29,-.925,31.345,.144,.16,1.23,.28,false],
		[12.795,-1.026,31.4,.238,.721,1.01,.44,false],
		[11.775,-.66,30.42,.182,-.03,.43,.82,false],
		[13.56,-.557,30.59,.155,-.42,.617,.91,false],
		[12.692,-.948,31.18,.134,-.231,.48,.86,false],
		[13.274,-.775,30.92,.175,-.4,.554,.917,false],
		[12.17,-.786,30.83,.166,-.52,.88,.92,false],
		[12.565,-.93,30.968,.162,-.64,.68,.97,false]]
	for item in picks:
		var p=Vector3(item[0],item[1],item[2])-site
		var n=Vector3(item[4],item[5],item[6]).normalized()
		var x=n.cross(UP).normalized().rotated(n,.22 if item[7] else sin(14.*item[0])*.91)
		var bend=.875+.14*p.y
		stalk(s,p-UP*p.y-.128*Vector3.RIGHT,p,bend)
		bloom(s,p,n,x,n.cross(x),item[3],Color(.47+.325*sin(item[0]*11.),.82,.56),bend,item[7])
	bud(s,Vector3(12.586,-.817,31.427)-site,_circle(.16),.21,Color.WHITE,.94)
	bud(s,Vector3(12.37,-.451,30.17)-site,_circle(-.77),.194,Color.WHITE,.88)
	s.set_material(mat)
	s.index()
	var anchors:Array[Transform3D]=[Transform3D(Basis.IDENTITY,site)]
	_batch(s.commit(),anchors,PackedColorArray([Color(.1,.5,.927,2.)]),0.,32.,true)

func _clump(close:bool,far_away:=false,portrait:=false)->ArrayMesh:
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	rng.seed=735913
	for i in (25 if close else (9 if far_away else 16)):
		var angle=i*2.39996+rng.randf_range(-.24,.24)
		var d=_circle(angle)
		var height=rng.randf_range(.357,.648)
		var r=rng.randf_range(.113,.191)
		var p=d*(.502*sqrt(fmod(.418+i*.61803,1.)))+UP*height
		var normal=(UP+_circle(angle+rng.randf_range(-.83,.83))*rng.randf_range(.64,2.36)).normalized()
		var right=normal.cross(d.cross(UP)).normalized()
		var tilt=rng.randf()*TAU
		right=right.rotated(normal,tilt)
		var axis=normal.cross(right)
		var tint=Color(rng.randf(),rng.randf(),rng.randf())
		if i>=17:
			p.y*=.64
			r*=1.24
		if i==5 or i==12:
			p.y*=1.113
			r*=1.11
		var bend=p.y*1.38
		if not close:
			# Both remote tiers match at the swap. Alpha encodes which secondary
			# heads recede; planted colours and the primary silhouettes persist.
			tint.a=.71 if i<9 else .56
			var span=r*3.31
			for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
				var q=p+normal*r*.25+span*((uv.x-.5)*right+(uv.y-.5)*axis)
				_vert(s,q,normal,tint,uv,FLOWER,bend)
		elif i==10 or i==15:
			bud(s,p,d,r,tint,bend)
		else:
			if portrait:
				stalk(s,p-d*.109-UP*p.y,p,bend)
			if portrait and (i<4 or i==5):
				bloom(s,p,normal,right,axis,r,tint,bend,i==5)
			else:
				if i>=16:tint.a=.86
				for j in 10:
					_vert(s,p,normal,tint,UV0,FLOWER,bend)
					for k in [j,j+1]:
						var a=(k+.5)*TAU/10.
						var v=Vector2(cos(a),sin(a))
						var u=right*v.x+axis*v.y
						_vert(s,p+r*(u*1.063+normal*.389),(normal-.57*u).normalized(),tint,UV0+.531*v,FLOWER,bend)
	s.set_material(mat)
	s.index()
	return s.commit()

func stalk(s,a,b,bend,initial:=0.):
	for d in [Vector3.RIGHT,Vector3.BACK]:
		var w=d*.0045
		for j in [0,1,2,0,2,3]:
			_vert(s,[a-w,a+w,b+w,b-w][j],UP,VIOLET,UV0,0.,bend if j>=2 else initial)

func bud(s,p,d,r,tint,bend):
	var q=p-.176*d
	stalk(s,q-UP*p.y,q,bend)
	for j in 6:
		var a=j*PI/6.
		var b=(j+1)*PI/6.
		stalk(s,p-d*.088*(1.+cos(a))+UP*.077*sin(a),p-d*.088*(1.+cos(b))+UP*.077*sin(b),bend,bend)
	var n=(d*.24-UP).normalized()
	for j in 15:
		for k in 3:
			for idx in [0,1,2,0,2,3]:
				var a=(j+(1 if idx==1 or idx==2 else 0))*TAU/15.
				var v=d.cross(UP)*cos(a)+n.cross(d.cross(UP))*sin(a)
				var t=(k+(1 if idx>=2 else 0))/3.
				var h=t*(.88+.086*cos(5.*a))
				var w=(.053+.316*sin(2.48*t))*(1.+.083*cos(5.*a))
				_vert(s,p+r*(n*h+w*v),(v+n*(t-.58)).normalized(),Color(.091,.17,.61).lerp(Color(.492,.611,1.),t),UV0,3.,bend)

func cup(t:float,a:float,tint:Color)->float:
	var depth=.438*t-.12*t*t+.124*t*t*t
	var folds=.047*cos(5.*a)+.014*sin(19.*a+6.*t)+.041*sin(a*2.+3.*tint.r)
	return depth+folds*t*t+.068*sin(3.*a+tint.r*6.)*t

func bloom(s,o,n,x,z,r,tint,bend,catch):
	# Smooth scallops; equal wind displacement for corolla, pollen and caught petal.
	var detail=r>.193 or catch
	var rings=[0.,.116,.282,.481,.66,.809,.933,1.017] if detail else [0.,.304,.694,1.017]
	var sections=100 if detail else 40
	for j in rings.size()-1:
		for k in sections:
			for idx in ([0,1,2] if j==0 else [0,1,2,0,2,3]):
				var a=(k+(1 if idx>=2 else 0))*TAU/sections
				var t=rings[j+(1 if idx==1 or idx==2 else 0)]
				var v=Vector2(cos(a),sin(a))
				var d=x*v.x+z*v.y
				var flute=cos(5.*a)
				var y=cup(t,a,tint)
				var normal=(n-d*(.445-.24*t+.36*t*t+.11*flute*t)+.25*sin(5.*a)*t*n.cross(d)).normalized()
				_vert(s,o+r*(d*t+n*y),normal,tint,UV0+v*(.5*t),5. if catch else 4.,bend)
	if detail:
		for i in 15:
			var a=TAU*i/15.
			var b=TAU*(i+1)/15.
			for d in [Vector3.ZERO,x*cos(a)+z*sin(a),x*cos(b)+z*sin(b)]:
				_vert(s,o+r*(d*.059+n*lerpf(.073,.019,d.length())),(n+d).normalized(),Color(.91,.71,.34),UV0,7.,bend)
	for k in 5:
		var a=TAU*k/5.+.2
		var dir=x*cos(a)+z*sin(a)
		var u=n.cross(dir)
		var p=o+r*(dir*.193+n*(.363+.068*sin(a*3.)))
		var base=o+dir*r*.022-n*r*.018
		for w in [u,dir]:
			for j in [0,1,2,0,2,3]:
				var v=[base-w*.012*r,base+w*.012*r,p+w*.009*r,p-w*.009*r][j]
				_vert(s,v,n,Color(.98,.786,.462),UV0,7.,bend)
		if detail:
			for ring in 7:
				for segment in 12:
					for m in [0,1,2,0,2,3]:
						var phi=TAU*(segment+int(m==1 or m==2))/12.
						var lat=PI*((ring+int(m>=2))/7.-.5)
						var f=(dir*cos(phi)+u*sin(phi))*cos(lat)+n*sin(lat)
						var grain=.88+.12*sin(phi*3.+lat*2.)
						_vert(s,p+r*(f*.039+n*(.013*f.dot(n)+.007*f.dot(dir))),f,Color(.91,.391*grain+.136*f.dot(n),.028),UV0,6.,bend)
			continue
		for j in 8:
			var l=TAU*j/8.
			var b=l+TAU/8.
			var v=dir*cos(l)+u*sin(l)
			var w=dir*cos(b)+u*sin(b)
			for h in [-1.,1.]:
				for f in [v,w,n*h]:
					_vert(s,p+r*(f*.04+n*n.dot(f)*.014),f,Color(.861,.311+.21*f.dot(n),.043),UV0,6.,bend)
	if catch:
		for j in 20:
			for k in 12:
				for idx in [0,1,2,0,2,3]:
					var uv=Vector2((k+int(idx==1 or idx==2))/6.-1.,(j+int(idx>=2))*2./20.-1.)
					var d=x*(.587+.06*uv.x-.319*uv.y)+z*(.163*uv.x+.078*uv.y)
					var t=d.length()
					var y=cup(t,atan2(d.dot(z),d.dot(x)),tint)
					y+=.019+.141*uv.x*uv.x+.082*uv.y*uv.y+.013*(1.+sin(3.*uv.y+2.*uv.x))
					_vert(s,o+r*(d+n*y),(n-z*uv.x*.78).normalized(),Color(.98,.187,.417),uv,FALLEN,bend)
