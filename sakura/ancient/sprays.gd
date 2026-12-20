extends Node3D
## A physical flowering branch in front of the main canopy, rooted in the
## inner bough above the southern buttress. All dimensions are in metres.

var film_detail:=false
var pts := PackedVector3Array()
var normals := PackedVector3Array()
var ink := PackedColorArray()
var uv := PackedVector2Array()
var faces := PackedInt32Array()
var material := ShaderMaterial.new()
var rng := RandomNumberGenerator.new()
const WOOD := Color(.102,.029,.026)
const SEPAL := Color(.231,.258,.045)
const RED := Color(.51,.032,.086)
const STEM := Color(.72,.24,.17)

func animate(t:float, night:float, gust:float, sun:Vector3) -> void:
	material.set_shader_parameter("clock",t)
	material.set_shader_parameter("night",night)
	material.set_shader_parameter("gust",gust)
	material.set_shader_parameter("sun",sun)

func put(p:Vector3,n:Vector3,c:Color,st:=Vector2(-2.,0.)) -> void:
	pts.append(p)
	normals.append(n)
	ink.append(c)
	uv.append(st)

func quad(a:int,b:int,c:int,d:int) -> void:
	faces.append_array(PackedInt32Array([a,b,c,a,c,d]))

func cane(path:Array, width:Array, c:Color, c2:Color, sides:=8) -> void:
	var axis:=Vector3(.03,.975,.2)
	for j in range(path.size()):
		var along:Vector3=(path[mini(j+1,path.size()-1)]-path[maxi(j-1,0)]).normalized()
		var b:=along.cross(axis).normalized()
		axis=b.cross(along).normalized()
		var start:=pts.size()
		for k in range(sides):
			var ang:=TAU*k/sides
			var n:=cos(ang)*axis+sin(ang)*b
			put(path[j]+n*width[j],n,c.lerp(c2,float(j)/(path.size()-1)))
			if j:
				var i:=start+k
				var h:=start+(k+1)%sides
				quad(i,h,h-sides,i-sides)

# Interpolate through the measured nodes so the flowers stay attached.
# Each ring widens around the node and carries a continuous bark coordinate.
func twig(path:Array,width:Array,tip_color:Color):
	var axis:=Vector3.UP
	var sides:=22
	var length:=0.
	var old:Vector3=path[0]
	var rings:=0
	for i in range(path.size()-1):
		var a:Vector3=path[maxi(i-1,0)]
		var b:Vector3=path[i]
		var c:Vector3=path[i+1]
		var d:Vector3=path[mini(i+2,path.size()-1)]
		var count:=clampi(ceili(b.distance_to(c)*32.),12,36)
		var bow:Vector3=(c-b).cross(Vector3(.62,.13,-.87)).normalized()*minf(b.distance_to(c)*.11,.043)*cos(2.28*i)
		for j in range(count+1 if i==path.size()-2 else count):
			var t:=j/float(count)
			var p:=b.cubic_interpolate(c,a,d,t)+bow*sin(t*PI)
			var along:Vector3=(b.cubic_interpolate(c,a,d,t+.001)-b.cubic_interpolate(c,a,d,t-.001)+bow*cos(t*PI)*.002*PI).normalized()
			var across:=along.cross(axis).normalized()
			axis=across.cross(along).normalized()
			length+=old.distance_to(p)
			old=p
			var knuckle:=exp(-pow(minf(t,1.-t)*10.,2.))
			var radius:=lerpf(width[i],width[i+1],t)*(1.+.38*knuckle+.046*sin(length*42.))
			for k in range(sides+1):
				var u:=float(k)/sides
				var ang:=TAU*u
				var n:=axis*cos(ang)+across*sin(ang)
				var flute:=1.+.063*sin(ang*3.+length*6.)+.038*sin(ang*7.-length*9.)
				var tint:=WOOD.lerp(tip_color,(i+t)/(path.size()-1))
				put(p+n*radius*flute,n,tint,Vector2(-5.-u,length))
				if k and rings:
					var g:=pts.size()-1
					quad(g-1,g,g-sides-1,g-sides-2)
			rings+=1

func leaf(root:Vector3,dir:Vector3,w:float):
	var vein:=dir.normalized()
	var across:=Vector3(-1.,-.36,.34).cross(vein).normalized()
	var front:=vein.cross(across)
	for i in 33:
		var t:=i/32.
		var p:=root+dir*t+front*w*sin(PI*t)*.51
		var size:=w*pow(maxf(.0001,sin(PI*pow(t,.77))),.84)*(.91 if i%2 else 1.)
		for j in 7:
			var s:=(j-3)/3.
			var tooth:=.003*absf(s)*absf(s)*(i%2)
			var v:=p+across*s*size+front*size*(absf(s)*.32+t*.27*s)+vein*tooth
			var n:=(front-across*(signf(s)*.32+t*.27)-vein*cos(PI*t)*.28).normalized()
			put(v,n,Color(.21,.34,.058),Vector2(4.+s,t))
			if i and j:
				var k:=pts.size()-1
				quad(k-8,k-7,k,k-1)

func petal(origin:Vector3,facing:Vector3,axis:Vector3,r:float,tilt:float) -> void:
	var across:=facing.cross(axis)
	var roll:=rng.randf_range(-.11,.11)
	var tone:=rng.randf_range(.78,1.)
	var close:=origin.y<3.8
	var rows:=(18 if film_detail else 16) if close else 10
	var columns:=(28 if film_detail else 25) if close else 13
	for i in rows:
		var t:=float(i)/(rows-1)
		for j in columns:
			var s:=2.*j/(columns-1)-1.
			var w:=.57*pow(sin(t*2.47),.82)+.021
			var x:=.065+t*(.93-.13*s*s)-pow(t,5.)*.123*exp(-s*s*45.)+.023*t*t*sin(s*8.+roll*26.)
			var y:=s*w
			var z:=t*tilt+.098*sin(PI*t)+.26*y*y+roll*y+.049*sin(s*5.+roll*7.)*t*t+.018*sin(s*12.+t)*t*t*t
			if film_detail and close:
				z+=.012*sin(s*18.+roll*6.)*t*t+.005*sin(s*29.+t*7.)*t
			var p:=origin+r*(axis*x+across*y+facing*z)
			var n:=(facing-axis*(tilt+.31*cos(PI*t))-across*(.52*y+roll)).normalized()
			put(p,n,Color(tone,.55,.67),Vector2(s,t))
			if i and j:
				var k:=pts.size()-1
				quad(k-columns-1,k-columns,k,k-1)

# Five curled overlapping lobes. The short calyx cups the lower third.
func furled_bud(p:Vector3,normal:Vector3,u:Vector3,v:Vector3,r:float,phase:float):
	for lobe in 5:
		var rotation:=phase+TAU*lobe/5.
		for row in 17:
			var t:=row/16.
			for col in 13:
				var s:=(col-6)/6.
				var a:=rotation+.76*s+.56*t
				var basis:=u*cos(a)+v*sin(a)
				var size:=.455*pow(maxf(.0001,sin(PI*pow(t,.85))),.62)
				var radius:=size*(1.04-.12*s*s+.062*s+.026*sin(8.*s))
				var pos:=p+r*(normal*(1.22*t-.21-.05*s*s*t)+radius*basis)
				var n:=(basis-normal*.97*cos(t*PI)).normalized()
				put(pos,n,Color.WHITE,Vector2(8.+s,t))
				if row and col:
					var k:=pts.size()-1
					quad(k-14,k-13,k,k-1)

func blossom(stem:Vector3,p:Vector3,normal:Vector3,r:float,bud:=false) -> void:
	var u:=Vector3.RIGHT.cross(normal).normalized()
	var v:=normal.cross(u)
	var calyx:=p-normal*r*.28
	cane([stem,stem.lerp(calyx,.6)+Vector3.UP*.016,calyx,p],
		[.0039,.0028,r*.069,r*.18],SEPAL,RED)
	var phase:=rng.randf()*TAU
	for i in range(5):
		var theta:=phase+TAU*i*.2
		var axis:=u*cos(theta)+v*sin(theta)
		var sepal:=p+axis*r*.215
		cane([calyx,sepal,sepal+axis*r*.095+normal*r*.118],
			[r*.037,r*.074,.0001],RED,SEPAL,5)
		if not bud:
			petal(p,normal,axis,r*rng.randf_range(.95,1.06),rng.randf_range(.11,.34))
	if bud:
		if film_detail and p.y<3.8:
			furled_bud(p,normal,u,v,r,phase)
			return
		cane([p-normal*.008,p,p+normal*r*.48,p+normal*r*.86,p+normal*r],
			[.002,r*.36,r*.45,r*.23,.0001],RED,Color(1.,.46,.71),16)
		return
	cane([p-normal*r*.05,p+normal*r*.021,p+normal*r*.094],
		[r*.196,r*.177,.0001],RED,Color(.77,.193,.14))
	for k in range(22 if p.y<3.8 else 14):
		var a:=phase+2.39996*k
		var axis:=u*cos(a)+v*sin(a)
		var x:=p+axis*r*.064
		var y:=p+r*(axis*rng.randf_range(.1,.413)+normal*rng.randf_range(.27,.56))
		var m:=x.lerp(y,.54)+normal*r*.052
		cane([x,m,y],[.0017,.00125,.001],STEM,Color(1.,.78,.43),5)
		var g:=(y-m).normalized()*.00325
		cane([y-g,y-g*.54,y,y+g*.58,y+g],[.00047,.0018,.00245,.00221,.0005],Color(.94,.235,.019),Color(1.,.78,.105),9)

func setup() -> void:
	rng.seed=941
	# First point lies on the axis measured in the exported Scaffold mesh.
	var branch:=[Vector3(-.02,12.52,9.23),Vector3(-.12,12.13,10.62),
		Vector3(-.08,11.17,12.83),Vector3(-.64,10.43,13.95),
		Vector3(-1.51,8.38,14.38),Vector3(-1.83,7.68,14.66),
		Vector3(-2.25,6.15,14.38),Vector3(-2.54,5.12,13.88),
		Vector3(-2.86,4.16,13.04),Vector3(-3.26,3.78,12.51),
		Vector3(-3.42,3.57,12.04),Vector3(-3.63,3.31,11.70),
		Vector3(-3.85,3.124,11.335),Vector3(-4.057,2.901,10.944),
		Vector3(-4.259,2.673,10.597)]
	twig(branch,[.125,.138,.119,.1,.08,.062,.055,.047,.035,.026,
		.021,.019,.014,.011,.005],Color(.159,.044,.031))
	twig([branch[11],Vector3(-3.99,3.28,11.34),Vector3(-4.28,3.12,11.03),
		Vector3(-4.49,3.08,10.89)],[.012,.009,.006,.0034],RED)
	leaf(branch[13],Vector3(-.031,.103,.127),.038)
	leaf(branch[13],Vector3(-.022,-.092,-.047),.022)
	leaf(branch[12],Vector3(-.039,.128,-.086),.036)
	leaf(branch[14],Vector3(-.011,.068,-.072),.026)
	leaf(Vector3(-4.28,3.12,11.03),Vector3(-.062,.073,.136),.039)
	leaf(Vector3(-4.28,3.12,11.03),Vector3(.027,-.068,.119),.029)
	# Authored positions in world space. No sprites or camera-following geometry.
	for spec in [
		[14,Vector3(-4.17,2.557,10.576),.086,Vector3(-.2,-1.,.36)],
		[14,Vector3(-4.334,2.664,10.567),.074,Vector3(-1.,-.28,.17)],
		[13,Vector3(-4.209,2.854,10.858),.083,Vector3(-1.,-.56,.18)],
		[13,Vector3(-3.913,2.788,10.965),.092,Vector3(-.32,-1.,-.08)],
		[12,Vector3(-4.067,3.10,11.206),.095,Vector3(-1.,-.51,.31)],
		[12,Vector3(-3.748,3.009,11.337),.086,Vector3(-.22,-1.,.22)],
		[11,Vector3(-3.634,3.211,11.662),.08,Vector3(-.7,-.6,-.11)],
		[11,Vector3(-3.744,3.419,11.778),.09,Vector3(-.31,-1.,-.36)],
		[-1,Vector3(-4.501,3.11,10.824),.075,Vector3(-.2,-1.,-.26)],
		[-1,Vector3(-4.458,2.954,10.85),.079,Vector3(-.69,-1.,.42)]]:
		var start:Vector3=Vector3(-4.42,3.095,10.933) if spec[0]==-1 else branch[spec[0]]
		blossom(start,spec[1],spec[3].normalized(),spec[2])
	for k in range(3,15):
		var origin:Vector3=branch[k]
		for j in range(3 if k>10 else 6):
			var a:=j*2.39996+k
			var dir:=Vector3(cos(a),rng.randf_range(-.84,.3),sin(a)).normalized()
			var p:=origin+dir*(.072 if k>10 else .135)
			blossom(origin,p,dir,.041 if k>10 else .074,k>10 or j%3==0)
	# Side shoots and bracts along the upper, woody part of the branch.
	for k in range(1,9):
		var base:Vector3=branch[k]
		var dir:=Vector3(cos(k*2.41),-.29,sin(k*2.41))
		var tip:=base+dir*rng.randf_range(.47,1.36)
		var elbow:=base.lerp(tip,.49)+Vector3.UP*.106
		cane([base,elbow,tip],[.029,.018,.005],WOOD,RED)
		for j in range(4):
			var angle:=TAU*.25*j
			var axis:=Vector3(cos(angle),-.47,sin(angle))
			blossom(tip,tip+axis*.107,axis.normalized(),.081,j==0)
	# Raised amber bud scales at the bases of the new shoots.
	for i in range(11,15):
		var base:Vector3=branch[i]
		var forward:Vector3=(branch[i]-branch[i-1]).normalized()
		for j in 4:
			var cross:=forward.cross(Vector3.UP).normalized().rotated(forward,j*1.571+i)
			var radius:float=[.019,.014,.011,.005][i-11]
			var heel:=base-forward*radius*1.4+cross*radius*.69
			var lip:=base+cross*radius*1.34+forward*radius*.33
			cane([heel,base+cross*radius*1.07,lip,lip+forward*.009+cross*.003],
				[radius*.31,radius*.59,radius*.45,.00035],WOOD,Color(.51,.152,.055),9)
	# A short new spur with buds at different stages.
	var spur:=Vector3(-4.123,2.872,10.738)
	twig([branch[13],Vector3(-4.092,2.846,10.794),spur],[.006,.004,.0021],RED)
	for j in 3:
		var dir:=Vector3(-.47,cos(j*2.1),sin(j*2.1)).normalized()
		blossom(spur,spur+dir*.049,dir,.031+.006*j,true)
	leaf(spur,Vector3(.015,.053,-.128),.031)
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=pts
	data[Mesh.ARRAY_NORMAL]=normals
	data[Mesh.ARRAY_TEX_UV]=uv
	data[Mesh.ARRAY_COLOR]=ink
	data[Mesh.ARRAY_INDEX]=faces
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var out:=MeshInstance3D.new()
	out.name="FivePetals"
	out.mesh=mesh
	var shader:=Shader.new()
	shader.code="""
shader_type spatial;
render_mode cull_disabled,specular_disabled;
#include "res://sakura/ancient/breeze.gdshaderinc"
uniform bool cinema=false;
varying vec3 orientation;
void vertex() {
	orientation=NORMAL;
	float distal=1.-smoothstep(3.,11.9,VERTEX.y);
	float pulse=sin(clock*1.9 + VERTEX.z*.29);
	VERTEX+=mix(swing(VERTEX),vec3(.018,-.012,.013)*pulse*(.58+gust),distal);
}
void fragment() {
	float sunlit=.3+.7*abs(dot(normalize(orientation),sun));
	vec3 base=COLOR.rgb;
	if(UV.x < -4.){
		float a=-UV.x-5.;
		float y=UV.y;
		vec2 cell=vec2(8.*a,y*53.+.17*sin(a*TAU));
		float hash=fract(sin(dot(floor(cell),vec2(137.31,23.62)))*2714.74);
		vec2 local=fract(cell)-.5;
		local.y+=.32*(hash-.5)+local.x*.18;
		float pore=(1.-smoothstep(.42,.95,length(local*vec2(2.5,12.))))*smoothstep(.38,.81,hash);
		float ring=pow(.5+.5*sin(379.*y+3.*sin(26.*y)+1.7*sin(a*TAU)+.37*sin(143.*y)),9.);
		float line=sin(a*TAU*16.+sin(42.*y))*.13+.081*sin(a*TAU*37.+y*61.);
		vec3 wood=mix(vec3(.081,.021,.025),vec3(.32,.103,.049),clamp(.44+.29*sin(17.*y+sin(4.*y)+a*TAU)+line,0.,1.));
		wood+=vec3(.42,.29,.135)*(.60*pore+.083*ring);
		float rim=pow(1.-abs(dot(VIEW,NORMAL)),3.);
		EMISSION=wood*(.26+.33*sunlit+rim*.58)*(1.-night*.64);
		ALBEDO=wood;
		if(cinema){
			float fine=sin(a*TAU*12.+2.4*sin(97.*y+sin(a*TAU*3.)))+.42*sin(102.*a+423.*y);
			float lip=pow(.5+.5*cos(a*TAU*21.+1.5*sin(83.*y)),8.);
			ALBEDO*=.83+.11*fine+.18*lip;
			EMISSION*=.68+.099*fine;
			EMISSION+=vec3(.096,.049,.027)*(lip*.52+.52*pore+rim*.61)*sunlit;
		}
	} else if(UV.x>6.){
		float t=UV.y;
		float s=UV.x-8.;
		float seam=smoothstep(.69,.97,abs(s));
		vec3 mantle=mix(vec3(.54,.026,.116),vec3(1.27,.52,.724),smoothstep(.11,.91,t));
		mantle*=1.-.32*seam-.09*pow(.5+.5*cos(24.*s+t*5.),6.);
		mantle=mix(vec3(.18,.11,.029),mantle,smoothstep(.06,.34,t+.086*abs(s)));
		ALBEDO=mantle*.43;
		EMISSION=mantle*(.26+.43*sunlit);
		BACKLIGHT=mantle*.29;
	} else if(UV.x>2.){
		float x=abs(UV.x-4.);
		float t=UV.y;
		float mid=1.-smoothstep(.01,.063,x);
		float ribs=pow(.5+.5*cos(54.*t-6.*x-1.8*x*x),14.);
		vec3 green=mix(vec3(.086,.093,.016),vec3(.41,.426,.068),.17+.46*t+.32*x);
		green+=vec3(.37,.28,.049)*(mid+.27*ribs);
		if(cinema){
			float side=sin(t*141.+sin(89.*x+t*22.)*.4-32.*x);
			green*=mix(vec3(.37,.717,.79),vec3(.85,1.,.84),x)*(.92+.051*side);
			BACKLIGHT=green*.36;
		}
		ALBEDO=green*.59;
		EMISSION=green*(.32+.387*sunlit)*(1.-.68*night);
	} else if(UV.x > -1.5){
		float t=UV.y;
		float s=UV.x;
		float veins=pow(.5+.5*cos(33.*s*(.68+.32*t)+sin(5.*t+s*3.)*.61),15.);
		float mid=1.-smoothstep(.0,.034,abs(s));
		float blush=smoothstep(.04,.87,t);
		base=mix(vec3(.73,.037,.16),vec3(1.63,.83,.99),blush);
		float fine=pow(.5+.5*cos(94.*s+2.*sin(t*10.+s*4.)),10.);
		base.gb*=1.-(.17*veins+.23*mid+.076*fine)*sin(3.14*t);
		base+=vec3(.36,.34,.28)*smoothstep(.85,1.,t)*(.34+.66*sunlit);
		float glow=pow(1.-min(1.,abs(dot(NORMAL,VIEW))),2.);
		base+=vec3(.29,.133,.175)*glow;
		base*=COLOR.r*(.52+.63*sunlit);
		EMISSION=base*mix(vec3(.74,.64,.69),vec3(.92,.51,.92),night);
		ALBEDO=base*.35;
		if(cinema){
			float ribs=cos(48.*s+4.*t*s+sin(7.*t+s*6.)+sin(t*7.));
			float stria=sin(159.*s+2.*sin(9.*t+3.*s)+1.95*ribs);
			float lip=smoothstep(.72,1.,max(t,abs(s)));
			float fold=.5+.5*sin(s*3.8+orientation.z*3.+.56*t);
			float heart=1.-smoothstep(.07,.54,t+.048*ribs);
			vec3 tissue=mix(vec3(1.,.52,.67),vec3(1.,1.02,1.03),1.-heart);
			tissue*=.762+.235*fold+.046*ribs+.024*stria;
			EMISSION*=tissue*.83;
			ALBEDO*=tissue*1.16;
			EMISSION+=vec3(.263,.139,.102)*lip*(.6+.4*sunlit);
			BACKLIGHT=base*vec3(.38,.26,.28);
		}
	} else {
		ALBEDO=base;
		EMISSION=base*(.19+smoothstep(.32,.91,base.r)*.82)*sunlit;
	}
	ROUGHNESS=.93;
}
"""
	material.shader=shader
	out.material_override=material
	out.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	out.visibility_range_end=52.
	add_child(out)
	pts.clear()
	normals.clear()
	ink.clear()
	uv.clear()
	faces.clear()
