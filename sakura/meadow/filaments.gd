extends "corolla.gd"

# One petal in its local radial/tangential frame. Dividing the arc at both
# shoulders allows real overlap; the loose sakura sample uses this same surface.
func tissue(u:float,t:float,phase:float)->Vector3:
	var l=.572+.438*sqrt(maxf(.0,1.-u*u))
	l*=1.+.051*sin(phase)+.015*sin(6.*u+phase)
	var r=t*l
	var a=.724*u+.041*sin(phase+t*2.74)
	var bend=.577*r-.34*r*r+.093*r*r*r
	var curl=(.146*u*u+.07*u+.032*sin(phase+u*3.1))*r
	var crown=(.078*sin(phase*2.6)+.031*sin(phase+7.*u)+.008*sin(19.*u+phase))*r*r
	return Vector3(cos(a)*r,sin(a)*r,bend+curl+crown)

func bloom(s,o,n,x,z,r,tint,bend,catch):
	if r<.19:
		super.bloom(s,o,n,x,z,r,tint,bend,catch)
		return
	# Different inclinations reveal the backs of the thin corollas, while
	# the flower with the fallen petal stays open to the camera.
	if not catch:
		var axis=Vector3.RIGHT
		n=n.rotated(axis,-.24-.19*sin(o.x*7.))
		x=(x-n*x.dot(n)).normalized()
		z=n.cross(x)
	var first=Basis(x,z,n)
	for blade in 5:
		var a=TAU*blade/5.
		var phase=tint.r*TAU+blade*2.418
		var m=Basis(x*cos(a)+z*sin(a),z*cos(a)-x*sin(a),n)
		var points=[]
		for j in 15:
			for k in 31:
				var u=sin(PI*(k/30.-.5))
				var t=j/14.
				var local=tissue(u,t,phase)
				var dir=m*local
				var tangent=tissue(u+.0005,maxf(t,.03),phase)-tissue(u-.0005,maxf(t,.03),phase)
				var ray=tissue(u,t+.001,phase)-tissue(u,t-.001,phase)
				var normal=m*ray.cross(tangent).normalized()
				var gate=(dir-n*local.z).dot(Vector3(-.726,.774,-.138))
				var color=Color(.5+.49*sin(phase),.5+.49*gate,clampf(local.z+.37,.0,1.))
				points.append([o+r*dir,normal,color,Vector2(u,t)])
		for j in 14:
			for k in 30:
				for offset in ([0,31,32] if j==0 else [0,31,32,0,32,1]):
					var pt=points[j*31+k+offset]
					_vert(s,pt[0],pt[1],pt[2],pt[3],9. if catch and blade==0 else 8.,bend)
	# A central pistil and six fine curving filaments with sculpted anthers.
	for k in 7:
		var a=TAU*k/6.+.283+.114*sin(12.*k+tint.r*8.)
		var d=x*cos(a)+z*sin(a)
		var u=n.cross(d)
		var h=.421+.077*sin(3.78*k+tint.r*14.)
		var reach=.188+.032*cos(2.71*k)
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
					var w=(.011-.004*t) if k<6 else (.039-.023*t)
					_vert(s,o+r*(center+w*dir),dir,Color(.94,.68,.257),UV0,7.,bend)
		for ring in 9:
			for segment in 16:
				for m in [0,1,2,0,2,3]:
					var phi=TAU*(segment+int(m==1 or m==2))/16.
					var lat=PI*((ring+int(m>=2))/9.-.5)
					var f=(d*cos(phi)+u*sin(phi))*cos(lat)+n*sin(lat)
					var crease=.71+.29*smoothstep(.018,.32,absf(f.dot(u)))
					var v=f*.03*crease+n*.014*f.dot(n)+u*.009*f.dot(u)
					_vert(s,o+r*(p+v),f,Color(.99,.401*crease,.051),UV0,6.,bend)

	if catch:
		for j in 24:
			for k in 14:
				for idx in [0,1,2,0,2,3]:
					var uv=Vector2((k+int(idx==1 or idx==2))/7.-1.,(j+int(idx>=2))/12.-1.)
					var u=.33*uv.x+.346*uv.y+.092
					var t=.574-.242*uv.y+.029*uv.x
					var pos=tissue(u,t,tint.r*TAU)
					pos.z+=.017+.098*uv.x*uv.x+.146*uv.y*uv.y+.011*sin(4.*uv.y+2.*uv.x)
					var normal=(n-z*uv.x*.74+x*(.16+uv.y*.83)).normalized()
					_vert(s,o+r*(first*pos),normal,Color(.98,.187,.417),uv,FALLEN,bend)

# Extra nodding buds: curved stem and fluted, partially opened petals.
func pendant(s,p:Vector3,r:float,lean:float):
	var arch=Vector3(lean,.0,.063)
	var base_point=p-arch-UP*.48
	var b=p-arch*.81+UP*.268
	var c=p-arch*.09+UP*.094
	var bend=.93
	for k in 17:
		var t=k/17.
		var u=(k+1)/17.
		super.stalk(s,base_point.bezier_interpolate(b,c,p,t),base_point.bezier_interpolate(b,c,p,u),bend*u,bend*t)
	var n=Vector3(.18*signf(lean),-1.,.17).normalized()
	var x=n.cross(Vector3.BACK).normalized()
	var z=n.cross(x)
	for blade in 5:
		for i in 10:
			for j in 10:
				for id in [0,1,2,0,2,3]:
					var u=(j+int(id==1 or id==2))*.2-1.
					var t=(i+int(id>=2))*.1
					var a=blade*TAU/5.+u*.727+.26*t
					var radial=x*cos(a)+z*sin(a)
					var pos=n*t*(1.12-.116*u*u+.033*sin(6.*a)) + radial*(.06+.566*sin(2.23*t)*(.98-.16*u*u))
					var normal=(radial+n*(1.5*t-1.)+.29*u*n.cross(radial)).normalized()
					var tint=Color(.069,.116,.346).lerp(Color(.372,.477,.954),t*(1.-.33*u*u))
					_vert(s,p+pos*r,normal,tint,Vector2(u,t),3.,bend)

func bud(s,p,d,r,tint,bend):
	if r>.205:
		pendant(s,p+Vector3(.101,.117,-.094),.143,.158)
	else:
		super.bud(s,p,d,r,tint,bend)

func setup(land,camera,film_detail:=false):
	super.setup(land,camera,film_detail)
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center=Vector3(12.8,land.ground(12.8,31.),31.)
	pendant(s,Vector3(11.945,-.741,31.24)-center,.129,-.144)
	s.set_material(mat)
	s.index()
	var at:Array[Transform3D]=[Transform3D(Basis.IDENTITY,center)]
	_batch(s.commit(),at,PackedColorArray([Color(.09,.58,1.,2.)]),0.,24.)
	raised_blossoms(land)

# Break up low, densely shaded areas on the slope and beside the approach.
func raised_blossoms(land):
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 3:
		var turn=j*2.39
		var d=_circle(turn)
		var n=(UP*(.68+.28*j)+Vector3.BACK+.57*d).normalized()
		var x=n.cross(UP).normalized().rotated(n,turn)
		var p=d*.195+UP*(.697+.062*cos(turn))
		stalk(s,d*.125,p,.83)
		super.bloom(s,p,n,x,n.cross(x),.183-.019*j,Color(.79-.22*j,.42,.31),.83,false)
	s.set_material(mat)
	s.index()
	var sites:Array[Transform3D]=[]
	var dyes=PackedColorArray()
	rng.seed=57345
	for i in 234:
		var far_slope=i>=49
		var cx=rng.randf_range(-9.,21.) if far_slope else rng.randf_range(5.4,19.5)
		var cz=rng.randf_range(78.,90.) if far_slope else rng.randf_range(7.8,15.4)
		for j in rng.randi_range(1,4):
			var x=cx+rng.randfn(.0,.668)
			var z=cz+rng.randfn(.0,.47)
			if far_slope:
				if absf(land.path_distance(x,z))<2.69:continue
			elif absf(x-15.36)<1.97 or absf(land.path_distance(x,z))<1.48:
				continue
			var tint=5. if j>0 or i%7>1 else (3. if i%7==0 else 4.)
			var w=rng.randf_range(1.62,2.31) if far_slope else rng.randf_range(.71,1.12)
			var h=rng.randf_range(1.,1.47) if far_slope else rng.randf_range(.94,1.26)
			# Keep the taller foreground petals below the sightline to the bend.
			if far_slope:
				h*=lerpf(.55,1.,smoothstep(2.65,5.21,absf(land.path_distance(x,z))))
				h*=lerpf(.44,1.,smoothstep(2.64,4.72,absf(x-6.64)))
				w*=.91
			var basis=Basis(UP,rng.randf_range(-.87,.59)).scaled_local(Vector3(w,h,w))
			sites.append(Transform3D(basis,Vector3(x,land.ground(x,z),z)))
			dyes.append(Color(.58,rng.randf(),rng.randf_range(.81,1.08),tint))
	_batch(s.commit(),sites,dyes,0.,0.)
