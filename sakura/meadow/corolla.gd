## Preserve all planted sites and the previous LODs. Use a continuous cup height
## for the five lobes of the corolla and the pink petal resting on top.
extends "clumps.gd"

# Small islands of taller blooms catch sunlight over the lower drifts.
func setup(land,camera,film_detail:=false):
	super.setup(land,camera,film_detail)
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	rng.seed=34059
	for j in 5:
		var d=_circle(2.4*j)
		var n=(d*.76+UP*.861+Vector3.BACK*.71).normalized()
		var x=n.cross(UP).normalized().rotated(n,1.25*j)
		var p=UP*(.624+.098*sin(j*4.32))+d*(.334+.051*cos(j))
		var r=.159+.031*cos(j*2.38)
		stalk(s,p-UP*p.y-d*.147,p,.89)
		super.bloom(s,p,n,x,n.cross(x),r,Color(rng.randf(),.314,.21),.89,false)
	s.set_material(mat)
	s.index()
	var spots:Array[Transform3D]=[]
	var colors=PackedColorArray()
	# The extra custom-data range is reserved for small white and pink groups.
	for i in 235:
		var x=rng.randf_range(-25.,45.)
		var z=rng.randf_range(7.,94.)
		var tint=3. if i%4==0 else (4. if i%4==1 else 5.)
		for j in rng.randi_range(3,8):
			var a=x+rng.randfn(.0,1.02)
			var b=z+rng.randfn(.0,.57)
			if absf(land.path_distance(a,b))<2.09:continue
			if b>27. and b<34. and absf(a-13.)<2.7:continue
			var p=Vector3(a,land.ground(a,b),b)
			if p.y< -6.8:continue
			var size=rng.randf_range(.73,1.01) if b<46. else rng.randf_range(1.16,1.56)
			var basis=Basis(UP,rng.randf_range(-.79,.79))
			spots.append(Transform3D(basis.scaled_local(Vector3(size,rng.randf_range(.87,1.25),size)),p))
			colors.append(Color(.6,rng.randf(),.95,tint))
	for flower in [Vector3(12.11,29.74,3.),Vector3(13.68,30.078,3.),Vector3(13.23,28.32,4.),Vector3(11.76,28.89,4.),Vector3(14.29,29.37,5.),Vector3(12.87,26.81,3.)]:
		var p=Vector3(flower.x,land.ground(flower.x,flower.y),flower.y)
		spots.append(Transform3D(Basis(UP,rng.randf_range(-.39,.39)).scaled_local(Vector3(.83,1.225,.83)),p))
		colors.append(Color(.5,.7,1.,flower.z))
	_batch(s.commit(),spots,colors,0.,0.)

func cup(t:float,a:float,tint:Color)->float:
	var seed=tint.r*TAU
	var petal=cos(5.*a+.045*sin(3.*a+seed))
	var lip=.078*petal+.041*sin(3.*a+seed)+.027*sin(2.*a+1.33*seed)
	var fluting=.012*sin(15.*a+2.*t+seed)+.006*sin(23.*a-4.*t)
	return .421*t-.196*t*t+.195*t*t*t+lip*t*t+fluting*t*t*t

func stalk(s,a,b,bend,initial:=0.):
	if initial!=0. or b.y-a.y<.41:
		super.stalk(s,a,b,bend,initial)
		return
	var p=a
	for i in 5:
		var t=(i+1)/5.
		var q=a.lerp(b,t)+Vector3(.032*sin(a.x*31.),0,.018)*sin(PI*t)
		super.stalk(s,p,q,bend*t,bend*i/5.)
		p=q

func bloom(s,o,n,x,z,r,tint,bend,catch):
	if r<.193 and not catch:
		super.bloom(s,o,n,x,z,r,tint,bend,catch)
		return
	# Use a smoothly varying normal through each fold.
	var rings=[0.,.103,.21,.31,.42,.53,.629,.724,.805,.877,.948,1.018]
	for j in rings.size()-1:
		for k in 60:
			for idx in ([0,1,2] if j==0 else [0,1,2,0,2,3]):
				var a=(k+int(idx>=2))*TAU/60.
				var t=rings[j+int(idx==1 or idx==2)]
				var v=Vector2(cos(a),sin(a))
				var d=x*v.x+z*v.y
				var y=cup(t,a,tint)
				var slope=(cup(t+.003,a,tint)-cup(t-.003,a,tint))/.006
				var across=(cup(t,a+.004,tint)-cup(t,a-.004,tint))/(.008*maxf(.025,t))
				var normal=(n-d*slope-n.cross(d)*across*.77).normalized()
				# Store the local radial direction in two spare channels for sun transmission.
				var color=Color(tint.r,.5+.5*d.x*t,.5+.5*d.y*t)
				_vert(s,o+r*(d*t+n*y),normal,color,UV0+v*(.5*t),5. if catch else 4.,bend)
	# A central pistil and six fine curving filaments with sculpted anthers.
	for k in 7:
		var a=TAU*k/6.+.283+.114*sin(12.*k+tint.r*8.)
		var d=x*cos(a)+z*sin(a)
		var u=n.cross(d)
		var h=.386+.075*sin(3.78*k+tint.r*14.)
		var reach=.178+.037*cos(2.71*k)
		if k==6:
			h=.218
			reach=.0
		var p=d*reach+n*h
		for j in 5:
			for side in 7:
				for idx in [0,1,2,0,2,3]:
					var t=(j+int(idx>=2))*.2
					var phi=(side+int(idx==1 or idx==2))*TAU/7.
					var dir=u*cos(phi)+d*sin(phi)
					var center=p*t+d*(.026*(1.-t)-.017*sin(PI*t))-n*.018*(1.-t)
					var w=(.014-.006*t) if k<6 else (.039-.023*t)
					_vert(s,o+r*(center+w*dir),dir,Color(.94,.68,.257),UV0,7.,bend)
		for ring in 9:
			for segment in 16:
				for m in [0,1,2,0,2,3]:
					var phi=TAU*(segment+int(m==1 or m==2))/16.
					var lat=PI*((ring+int(m>=2))/9.-.5)
					var f=(d*cos(phi)+u*sin(phi))*cos(lat)+n*sin(lat)
					var crease=.71+.29*smoothstep(.018,.32,absf(f.dot(u)))
					var v=f*.032*crease+n*.018*f.dot(n)+u*.009*f.dot(u)
					_vert(s,o+r*(p+v),f,Color(.99,.401*crease,.051),UV0,6.,bend)
	if catch:
		for j in 24:
			for k in 14:
				for idx in [0,1,2,0,2,3]:
					var uv=Vector2((k+int(idx==1 or idx==2))/7.-1.,(j+int(idx>=2))/12.-1.)
					var d=x*(.569+.044*uv.x-.285*uv.y)+z*(.166*uv.x+.105*uv.y+.04*uv.y*uv.y)
					var y=cup(d.length(),atan2(d.dot(z),d.dot(x)),tint)
					y+=.016+.162*uv.x*uv.x+.096*uv.y*uv.y+.013*sin(2.*uv.y+2.*uv.x)
					_vert(s,o+r*(d+n*y),(n-z*uv.x*.89+x*(.32+uv.y*.72)).normalized(),Color(.98,.187,.417),uv,FALLEN,bend)
