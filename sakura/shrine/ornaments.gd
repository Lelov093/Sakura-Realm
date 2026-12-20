extends "tiles.gd"

# Rounded inset strips and small hand-set rivets catch narrow highlights.
func facade():
	super.facade()
	var state=rng.state
	for side in [-1.,1.]:
		for z in [-2.62,-1.3,.0,1.3,2.62]:
			var p=Vector3(2.94*side,.576,z)
			box(p,Vector3(.191,.264,.171),EBONY)
			tube(p+X*side*.091,p+X*side*.125,.036,GOLD,14,.024)
		for y in [.938,1.414]:
			var start=Vector3(DOOR+side*1.024,y,2.659)
			var stop=Vector3(2.94*side,y,2.659)
			tube(start+Y*.042,stop+Y*.042,.021,CYPRESS,10)
			for j in 4:
				var p=start.lerp(stop,(j+.5)/4.)+Z*.033
				tube(p,p+Z*.018,.021,GILT,12,.015)
		for j in 6:
			var p=Vector3(side*(.222+.471*j),.558,2.795)
			var q=Vector3(p.x+.114*side,.558,2.795)
			tube(p,q,.037,LAC)
			tube(p+Z*.027,p+Z*.054,.031,GOLD,12,.019)
	# A slim return on the moon window and aged metal on the sill.
	hoop(WINDOW+Z*.038,.964,.024,LAC,96)
	hoop(WINDOW+Z*.072,.897,.014,CYPRESS,96)
	for j in 56:
		var x=rng.randf_range(-.953,.953)
		var i=rng.randi_range(0,4)
		bank(Vector3(DOOR+x,i*.132+.135,4.105-i*.305),.106,.127,0.,3)
	rng.state=state

func tiles():
	super.tiles()
	var state=rng.state
	for i in 45:
		var u=i/22.-1.
		var pos=roof(u,1.,1.)+Z*.074+Y*.015
		die=1.
		hoop(pos,.064,.009,SLATE,16)
		die=-1.
		if i%11==0:
			var r=.099 if i==0 or i==44 else .066
			hoop(pos+Z*.008,r,.012,GILT,24)
			crest(pos+Z*.013,r*.7,GOLD)
	for side in [-1.,1.]:
		var p=roof(side,.0,1.)+Y*.208+Z*.19
		crest(p,.088,CYPRESS)
		tube(p,p+Z*.036,.026,GILT,12)
	# Collect a few petals in low points of the swept tiles.
	for u in [-.875,-.43,-.169,.52,.78]:
		for k in 21:
			var a=u+rng.randfn(.0,.043)
			var t=.857+.113*rng.randf()
			var p=roof(a,t,1.)+Y*(.062+.019*cos(a*44.*PI))
			var axis=(roof(a+.01,t,1.)-roof(a,t,1.)).normalized()
			var down=(roof(a,t+.01,1.)-roof(a,t,1.)).normalized()
			var ang=rng.randf()*TAU
			var v=(cos(ang)*axis+sin(ang)*down)*.061
			var w=(sin(ang)*axis-cos(ang)*down)*.035
			var col=Color("fe80a7").lerp(Color("ffe1e0"),rng.randf())
			for h in [-1.,1.]:
				quad(p-v,p+w*h+Y*.012,p+v+w*h*.38+Y*.021,p+v*.73,col)
	rng.state=state
