# Reuse the realm's carpentry primitives, braided rope, bell and lanterns.
extends "res://sakura/realm/shrine.gd"

const VERMILION=Color("bd4835")
const WINE=Color("60233b")
const IVORY=Color("ffe3be")
const CYPRESS=Color("9a503e")
const RIDGE=Color("38416a")
const SLATE=Color("505b86")
const GILT=Color("e9a65b")
const STONE=Color("978b9c")
const AT=Vector3(12.84,.12,4.18)
const TURN=.34
const SIZE=.966

func roof(u:float,t:float,side:float):
	var lift=pow(absf(u),3.6)
	return Vector3((2.34+1.25*t)*u,5.94-3.67*t+1.39*t*t+lift*(.21+.38*t),side*3.23*t)

# A deep swept roof over the veranda, with ceramic courses, a copper lip
# and a second, smaller gable shielding the lanterns over the stairs.
func tiles():
	for side in [-1.,1.]:
		for k in 40:
			var u=k/20.-1.
			for j in 12:
				var a=j/12.
				var b=(j+1.)/12.
				var p=roof(u,a,side)
				var q=roof(u,b,side)
				var r=roof(u+.05,b,side)
				var s=roof(u+.05,a,side)
				var tile=RIDGE.lerp(SLATE,.33+.33*rng.randf()+.21*a)
				if side>0:quad(p,q,r,s,tile)
				else:quad(p,s,r,q,tile)
				beam(p,q,.041,.045,SLATE)
				if j%2==0:
					beam(q+Vector3.UP*.009,r+Vector3.UP*.009,.018,.027,RIDGE)
				if j==11:
					beam(q,r,.17,.2,WINE)
					beam(q+Vector3.UP*.066,r+Vector3.UP*.066,.093,.23,SLATE)
					beam(q-Vector3.UP*.09,r-Vector3.UP*.09,.044,.212,GILT)
					if k%2==0:beam(q-Vector3.UP*.18,q-Vector3.UP*.28-Vector3(0,0,.72*side),.127,.108,CYPRESS)
		for sign_x in [-1.,1.]:
			for i in 12:
				var p=roof(sign_x,i/12.,side)
				var q=roof(sign_x,(i+1.)/12.,side)
				beam(p,q,.22,.24,RIDGE)
				beam(p-Vector3.UP*.13,q-Vector3.UP*.13,.15,.14,GILT)
				var foot=Vector3(2.19*sign_x,3.51,0.)
				quad(p,q,foot+Vector3(0,0,q.z),foot+Vector3(0,0,p.z),WINE)
		for i in 12:
			var a=side*i*.201
			var b=side*(i+1.)*.201
			var p=Vector3(a,6.01+.007*a*a*a*a,0)
			var q=Vector3(b,6.01+.007*b*b*b*b,0)
			beam(p,q,.23,.32,RIDGE)
			beam(p+Vector3.UP*.091,q+Vector3.UP*.095,.072,.34,SLATE)
		turned(Vector3(side*2.376,6.288,0),[Vector2(.131,-.091),Vector2(.169,.11),Vector2(.079,.15),Vector2(.091,.23),Vector2(.0,.367)],GILT)
		for i in 14:
			var t=i/14.
			var t1=(i+1.)/14.
			var p=Vector3(1.92*t*side,5.26-2.26*t+.89*t*t,3.65-.33*t)
			var q=Vector3(1.92*t1*side,5.26-2.26*t1+.89*t1*t1,3.65-.33*t1)
			var back=Vector3(0,.27,-1.94)
			if side>0:quad(p,q,q+back,p+back,SLATE)
			else:quad(q,p,p+back,q+back,SLATE)
			beam(p,p+back,.049,.064,RIDGE)
			beam(p,q,.17,.21,RIDGE)
			beam(p-Vector3.UP*.13,q-Vector3.UP*.13,.12,.148,IVORY)
			beam(p-Vector3.UP*.209,q-Vector3.UP*.209,.087,.108,VERMILION)
			var foot=Vector3(0,3.57,3.18)
			quad(p,q,foot+Vector3.RIGHT*q.x,foot+Vector3.RIGHT*p.x,WINE)
		beam(Vector3(0,5.21,3.67),Vector3(0,5.58,1.45),.2,.19,RIDGE)
		beam(Vector3(0,4.9,3.58),Vector3(1.31*side,3.64,3.24),.105,.108,VERMILION)
	# Five petal crest set into the gable.
	for i in 5:
		var a=i*TAU/5.
		var dir=Vector3(sin(a),cos(a),0)
		var tangent=Vector3(-dir.y,dir.x,0)
		var p=Vector3(0,4.145,3.49)
		quad(p,p+dir*.148-tangent*.088,p+dir*.244,p+dir*.148+tangent*.088,GILT)
	for i in [-1.,1.]:
		box(Vector3(.36*i,3.77,3.31),Vector3(.61,.074,.161),GILT)

# Resting petals use the actual curved roof surface, catching in the
# hollows of the eaves, with no change to the airborne simulation.
func confetti():
	var state=rng.state
	for i in 91:
		var u=rng.randf_range(-.965,.965)
		var t=rng.randf_range(.19,.98)
		var slope=1. if i%4 else -1.
		for k in rng.randi_range(1,8):
			var a=clampf(u+.04*rng.randfn(),-.99,.99)
			var b=clampf(t+.047*rng.randfn(),.03,.966)
			if slope>0. and absf(a)<.49 and b>.51:continue
			var p=roof(a,b,slope)+Vector3.UP*.043
			var along=(roof(a+.01,b,slope)-roof(a,b,slope)).normalized()
			var across=(roof(a,b+.01,slope)-roof(a,b,slope)).normalized()
			var angle=rng.randf()*TAU
			var half_width=rng.randf_range(.013,.034)
			var v=(cos(angle)*along+sin(angle)*across)*half_width
			var w=(sin(angle)*along-cos(angle)*across)*half_width*1.43
			var tint=Color("fe8eac").lerp(Color("fff3dd"),rng.randf())
			for sign_x in [-1.,1.]:
				quad(p-w,p+v*sign_x-w*.23+Vector3.UP*.009,p+v*sign_x*.7+w,p+w*.76,tint)
	for x in [-2.65,2.65]:
		bank(Vector3(x,.744,0),.28,2.6,0.,92)
	rng.state=state

func plinth():
	box(Vector3(0,-.37,0),Vector3(5.72,1.34,5.51),Color("665c79"))
	for i in 10:
		box(Vector3(-2.62+.58*i,.293,2.67),Vector3(.56,.35,.36),STONE)
	for i in 28:
		box(Vector3(0,.646,i*.205-2.7),Vector3(5.94,.184,.2),CYPRESS)
	for i in 5:
		var z=4.02-i*.299
		var h=.016+i*.149
		box(Vector3(0,h,z),Vector3(2.39-i*.057,.18,.393),STONE)
		bank(Vector3(0,h+.093,z),1.13-i*.031,.165,0,51)
	for sign_x in [-1.,1.]:
		beam(Vector3(sign_x*1.19,.86,4.12),Vector3(sign_x*1.19,1.59,2.73),.097,.126,VERMILION)
		for j in 4:
			var p=Vector3(sign_x*1.19,.437+j*.215,4.09-j*.433)
			box(p,Vector3(.117,.886,.119),WINE if j%3 else VERMILION)
			if j%3==0:turned(p+Vector3.UP*.46,[Vector2(.116,-.083),Vector2(.09,.04),Vector2(.069,.093),Vector2(.0,.165)],GILT,12)
		for k in 4:
			var z=2.68-1.76*k
			box(Vector3(sign_x*2.87,1.127,z),Vector3(.122,.94,.122),VERMILION)
			box(Vector3(sign_x*2.87,1.6,z),Vector3(.17,.07,.17),GILT)
		for h in [1.09,1.27,1.49]:
			box(Vector3(sign_x*2.87,h,0),Vector3(.087,.083,5.54),VERMILION)
			box(Vector3(sign_x*2.03,h,2.68),Vector3(1.69,.083,.087),VERMILION)

func facade():
	box(Vector3(0,2.22,0),Vector3(4.29,2.98,3.47),WINE)
	for side in [-1.,1.]:
		# Solid cedar double doors, warm paper in the two side bays.
		for k in 7:
			box(Vector3(side*(.066+k*.118),1.9,1.808),Vector3(.114,2.32,.096),CYPRESS)
		for y in [1.02,1.62,2.78,3.09]:
			box(Vector3(side*.435,y,1.89),Vector3(.85,.093,.084),VERMILION)
			box(Vector3(side*.737,y,1.946),Vector3(.19,.07,.032),GILT)
		box(Vector3(side*.105,2.,1.92),Vector3(.064,.341,.048),GILT)
		window(Vector3(side*1.525,2.15,1.77),Vector3(1.063,1.582,.05))
		window(Vector3(side*2.174,2.15,0),Vector3(.048,1.61,2.83))
		for i in range(-2,3):
			box(Vector3(side*1.525+i*.206,2.15,1.829),Vector3(.036,1.63,.041),CYPRESS)
		for i in range(-6,7):
			box(Vector3(side*2.21,2.15,.218*i),Vector3(.037,1.65,.04),CYPRESS)
		box(Vector3(side*2.094,2.13,1.819),Vector3(.136,2.074,.151),WINE)
		for y in [1.32,1.52,2.05,2.61,2.8,2.97]:
			box(Vector3(side*1.53,y,1.858),Vector3(1.083,.047,.078),CYPRESS)
			box(Vector3(side*2.23,y,0),Vector3(.071,.055,2.89),CYPRESS)
		for z in [-2.24,2.24]:
			for x in [.882,2.42]:
				var at=Vector3(side*x,0,z if x>2. else signf(z)*1.84)
				turned(at,[Vector2(.18,.72),Vector2(.131,.94),Vector2(.116,3.21),Vector2(.16,3.49)],VERMILION,12)
				for y in [.795,3.11,3.47]:
					box(at+Vector3.UP*y,Vector3(.32,.133,.321),GILT)
				for j in 3:
					box(at+Vector3.UP*(3.28+j*.14),Vector3(.391+.212*j,.135,.38+.18*j),WINE if j==1 else VERMILION)
			box(Vector3(0,3.67,z),Vector3(5.88,.213,.39),WINE)
			box(Vector3(0,3.39,z),Vector3(5.67,.17,.229),VERMILION)
		if side<0.:
			for x in [-2.41,2.41]:
				box(Vector3(x,3.48,0),Vector3(.26,.23,5.48),VERMILION)
		for j in range(-4,5):
			var z=j*.439
			var y=5.72-absf(z)*.677
			box(Vector3(side*(2.3+.389*absf(z)),(y+3.65)*.5,z),Vector3(.126,y-3.65,.071),CYPRESS)
		for z in [-1.,1.]:
			beam(Vector3(side*2.31,5.73,0),Vector3(side*3.1,3.79,2.23*z),.119,.125,VERMILION)
		for z_end in [-1.466,1.466]:
			box(Vector3(side*2.214,2.121,z_end),Vector3(.127,1.86,.101),WINE)
		var hook=Vector3(side*1.865,2.78,2.77)
		window(hook,Vector3(.348,.557,.34))
		beam(hook+Vector3.UP*.31,hook+Vector3.UP*.88,.036,.036,GILT)
		for y in [-.3,.3]:
			box(hook+Vector3.UP*y,Vector3(.48,.074,.477),RIDGE)
			box(hook+Vector3.UP*(y*.85),Vector3(.414,.023,.411),GILT)
		for dy in [-.159,.159]:box(hook+Vector3.UP*dy,Vector3(.365,.016,.365),CYPRESS)
		for x in [-.18,.18]:
			for z in [-.18,.18]:box(hook+Vector3(x,0,z),Vector3(.043,.573,.043),WINE)
		turned(hook,[Vector2(.003,-.572),Vector2(.061,-.566),Vector2(.037,-.404),Vector2(.081,-.366),Vector2(.0,-.314)],VERMILION)
	adorn()

var paper=ShaderMaterial.new()

func shader_from(name_:String)->Shader:
	return preload("../spring/carpentry.gdshader") if name_=="carpentry" else preload("../spring/paper.gdshader")

func setup(land):
	rng.seed=981
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	pose=Transform3D(Basis(Vector3.UP,TURN).scaled_local(Vector3.ONE*SIZE),AT)
	sites.append(Vector3(AT.x,AT.z,1.15))
	plinth()
	facade()
	tiles()
	confetti()
	pose=Transform3D.IDENTITY
	# Blend the axes of the angled steps and the original winding path.
	var start=AT+Basis(Vector3.UP,TURN)*Vector3(0,0,4.16*SIZE)
	for i in 24:
		var z=start.z+.29+i*.49
		var fade=smoothstep(0.,5.,float(i))
		var x=lerpf(start.x+.12*i,land.path_x(z),fade)
		var h=lerpf(.06,land.ground(x,z)+.033,fade)
		var p=Vector3(x,h,z)
		var w=rng.randf_range(1.63,2.04)
		var yaw=lerpf(TURN,.48,fade)+rng.randf_range(-.092,.091)
		box(p,Vector3(w,.101,.43),STONE,Basis(Vector3.UP,yaw))
		bank(p+Vector3.UP*.052,w*.5,.173,yaw,44)
	for s in [Vector2(1,11.3),Vector2(-1,16.1),Vector2(1,23.8)]:
		var x=land.path_x(s.y)+s.x*2.64
		stone_lantern(Vector3(x,land.ground(x,s.y),s.y))
	var glow=OmniLight3D.new()
	glow.position=AT+Vector3(.61,2.37,2.73)
	glow.light_color=Color("ffb675")
	glow.omni_range=6.4
	lights.append(glow)
	add_child(glow)
	var mat=ShaderMaterial.new()
	mat.shader=shader_from("carpentry")
	mat.set_shader_parameter("grain",land.grain)
	st.set_material(mat)
	st.index()
	var frame=MeshInstance3D.new()
	frame.mesh=st.commit()
	add_child(frame)
	st=null
	paper.shader=shader_from("paper")
	var windows=MultiMesh.new()
	windows.transform_format=MultiMesh.TRANSFORM_3D
	windows.mesh=BoxMesh.new()
	windows.instance_count=panes.size()
	for i in panes.size():windows.set_instance_transform(i,panes[i])
	var lit=MultiMeshInstance3D.new()
	lit.multimesh=windows
	lit.material_override=paper
	add_child(lit)

func animate(t,night):
	paper.set_shader_parameter("evening",night*(1.+.035*sin(t*2.1)))
	for light in lights:light.light_energy=(.47+night*(2.17+.054*sin(t*2.1)))*(.47 if light.omni_range<3. else 1.)
