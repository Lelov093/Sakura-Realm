extends RefCounted
## Mouse capture and movement for the interactive scene only.
const GRAVITY=16.0
const TAKEOFF=5.2
var airborne:=false
var vertical:=0.
var captured:=false

func capture(owner):
	if owner.get_viewport()!=owner.get_tree().root or "automated" in OS.get_cmdline_user_args():return
	if not owner.get_window().has_focus():return
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	captured=true

func release():
	if captured:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	captured=false

func pointer(owner,event):
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		capture(owner)
	if event is InputEventMouseMotion and captured and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		# Screen pixels keep the sensitivity independent of canvas stretch.
		var sensitivity=.00225*clampf(owner.zoom/55.,.49,1.14)
		owner.angle-=event.screen_relative*sensitivity
		owner.angle.y=clampf(owner.angle.y,-1.5,1.5)

func reset():
	airborne=false
	vertical=0.

func jump():
	if airborne:return
	airborne=true
	vertical=TAKEOFF

func rise(y:float,ground:float,dt:float)->float:
	# Integrate in world space, even when moving uphill or crossing a crest.
	var next=y+vertical*dt-.5*GRAVITY*dt*dt
	vertical-=GRAVITY*dt
	if next<=ground and vertical<=0.:
		reset()
		return ground
	return maxf(ground,next)

func flight_axis()->float:
	var up=Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_E)
	var down=Input.is_physical_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_Q)
	return float(up)-float(down)
