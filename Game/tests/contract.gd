extends SceneTree
## Deterministic gameplay contracts for checkpoints, movement, flight,
## switches and controls. All save tests use an in-memory string.

const Patrol := preload("res://patrol.gd")
const Pilot := preload("res://pilot.gd")
const Helm := preload("res://helm.gd")
const Wire := preload("res://wire.gd")
const STEP := 1.0 / 60.0
const SIZE := Vector2(390, 810)
var count := 0
var bad := 0

func expect(valid: bool, label: String) -> void:
	count += 1
	if not valid:
		bad += 1
		print("PRIEHRADA FAIL ",label)

func movement() -> void:
	var p := Patrol.new()
	p.voyage()
	for i in 180:
		p.walk(STEP,Vector2.UP,Vector2.ZERO,0,false,false)
	expect(p.boots.z < -13 and p.on_ground,"forward motion")
	for i in 160:
		p.walk(STEP,Vector2.UP,Vector2.ZERO,0,false,false)
	expect(p.boots.z >= p.Dock.SOUTH+p.Dock.RADIUS-0.01,"closed deck")
	p.foot(Vector3(p.dock.gap_x,0,-21))
	for i in 145:
		p.walk(STEP,Vector2.UP,Vector2.ZERO,0,true,false)
	expect(p.boots.z < p.Dock.NORTH,"open crossing")
	p.foot(Vector3(0,0,1.8))
	p.walk(STEP,Vector2.ZERO,Vector2(7.21,6.11),p.DASH,false,false)
	expect(absf(p.yaw) < PI and p.pitch == -1.32 and p.boost>0,"pitch and yaw limits")
	var rest := p.rest
	p.walk(STEP,Vector2.ZERO,Vector2.ZERO,0,false,false)
	p.walk(STEP,Vector2.ZERO,Vector2.ZERO,p.DASH,false,false)
	expect(p.rest<rest,"dash recharge")
	p.foot(Vector3(-6.7,0,-1.7))
	for i in 37:
		p.walk(STEP,Vector2.UP,Vector2.ZERO,p.DASH,false,false)
	expect(p.boots.z > -3.33,"no tunnelling into a turbine")
	expect(not p.dock.sight(Vector3(-6.7,1,-1.7),Vector3(-6.7,1,-9)),"sight blocked by drum")
	expect(p.dock.sight(Vector3(-6.7,3,-1.7),Vector3(-6.7,3,-9)),"sight over drum")
	p.enter(2,0)
	p.foot(Vector3(-p.Dock.LOOP,0,-0.39))
	for i in 100:
		p.walk(STEP,Vector2.UP,Vector2.ZERO,0,false,false)
	expect(absf(p.boots.y-p.Dock.HEIGHT)<0.02 and p.on_ground,"upper service bridge")
	p.foot(Vector3(3.1,0,-5.7))
	for i in 58:
		p.walk(STEP,Vector2.UP,Vector2.ZERO,0,false,false)
	expect(p.boots.z > -8,"channel barriers")
	p.enter(3,0)
	for i in 84:
		p.walk(STEP,Vector2.RIGHT,Vector2.ZERO,0,false,false)
	expect(p.boots.x < p.Dock.JETTY,"jetty barrier")

func pulse() -> void:
	var p := Patrol.new()
	p.voyage()
	p.pitch = 1.0 # Shoot into air so a kill does not vent heat early.
	for j in 110:
		p.prep_tool(STEP,p.FIRE)
	expect(p.shots==10 and p.hot>0,"ten-shot thermal cutoff")
	for i in 91:
		p.prep_tool(STEP,0)
	expect(p.hot==0 and p.heat<0.01,"cooling")
	p.voyage()
	var owner := p.bots[0]
	owner.aim = p.boots+Vector3.UP
	p.volley(owner,1)
	var old := p.bolts[0]
	old.pos = p.boots + Vector3(0,1.31,-1.5)
	p.prep_tool(STEP,p.RETURN | p.FIRE)
	p.flight(old,STEP)
	expect(old.returning and p.total==80 and p.guard and p.shots==0,"timed return wins over fire")
	for i in 31:
		if old.left > 0:
			p.flight(old,STEP)
	expect(owner.health<=0 and p.fallen==1 and p.returned==1,"return finds source")
	p.voyage()
	for j in 250:
		p.prep_tool(STEP,p.RETURN)
	expect(not p.guard and p.lock>0,"field exhausted")
	for j in 260:
		p.prep_tool(STEP,0)
	expect(p.strength==100 and p.lock==0,"field restored")
	p.enter(1,0)
	var unit := p.bots[0]
	var before := unit.health
	p.damage(unit,20,false)
	expect(unit.health==before and p.dynamo==74,"coil protection")
	p.damage(unit,86,true)
	expect(p.dynamo==0 and unit.stagger>0,"return overloads coil")
	p.enter(1,1)
	p.foot(Vector3(0,0,-31.2))
	var dir := p.eye().direction_to(p.source())
	expect(p.coil_target(dir),"coil lies on aim ray")
	for i in 4:
		p.trip_dynamo(19)
	expect(p.dynamo==0,"four coil hits")
	p.enter(3,1)
	p.damage(p.captain,9999,false)
	expect(p.captain.phase == 1 and p.linked(),"first escort")
	p.damage(p.captain,9999,false)
	expect(p.captain.phase == 1 and p.captain.health > 0,"escort protection")
	p.enter(3,0)
	p.surge(p.boots + Vector3.FORWARD,-1)
	var ring := p.bolts[0]
	ring.range_m = 0.96
	p.guard = true
	p.ripple(ring,STEP)
	expect(p.armour<100 and ring.spent,"pressure reaches through field")
	var armour := p.armour
	p.hurt_time = 0
	p.boots.y = 0.81
	ring.spent = false
	p.ripple(ring,STEP)
	expect(p.armour==armour,"jump clears pressure")

func persistence() -> void:
	var p := Patrol.new()
	var cfg := Wire.new()
	expect(not cfg.allowed,"no access to real save")
	expect(cfg.bind("fire",KEY_W) and cfg.bindings.north==KEY_F,"binding swap")
	expect(not cfg.bind("fire",KEY_ESCAPE) and not cfg.bind("guard",KEY_P),"reserved shortcuts")
	cfg.aim_help=2
	cfg.still=true
	p.voyage()
	var pilot := Pilot.new()
	while p.index()<3 and pilot.age<8000:
		pilot.advance(p)
	var section := p.index()
	var old := p.total
	cfg.remember(p)
	expect(section==3 and p.hauled==3 and p.valves==3 and cfg.usable(cfg.slot),"checkpoint fields")
	var raw := cfg.pack()
	var copy := Wire.new()
	expect(copy.unpack(raw) and copy.still and copy.aim_help==2 and copy.bindings.north==KEY_F,"settings survive round trip")
	var restored := Patrol.new()
	expect(copy.resume(restored) and restored.index()==section and restored.total==old and restored.hauled==3,"resume right section")
	var snapshot := restored.backup.duplicate()
	restored.hauled+=1
	restored.total+=777
	restored.armour=0
	restored.defeated()
	restored.restart()
	expect(restored.armour==100 and restored.hauled==3 and restored.total==old and restored.attempts==1 and restored.backup==snapshot,"retry does not duplicate rewards")
	var junk := Wire.new()
	expect(not junk.unpack("{") and not junk.unpack("null"),"reject malformed data")
	expect(junk.unpack('{"difficulty":29,"slot":{"part":16}}') and junk.difficulty==2 and junk.slot.is_empty(),"discard malformed checkpoint")
	expect(not junk.resume(Patrol.new()),"cannot resume an empty slot")
	restored.voyage()
	restored.boots = restored.dock.beacons[0] - Vector3.UP
	restored.buoy()
	restored.buoy()
	expect(restored.hauled==1 and restored.total==320,"single pickup")
	restored.state=Patrol.REPAIR
	restored.boots=restored.dock.stations[0] + Vector3.BACK*1.6
	restored.service(STEP,Patrol.USE)
	restored.boots=Vector3.ZERO
	restored.service(STEP,0)
	expect(not restored.servicing and restored.valves==0,"out-of-reach service cancelled")

func tap(index: int, point: Vector2, pushed: bool) -> InputEventScreenTouch:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = pushed
	return event

func device() -> void:
	var cfg := Wire.new()
	var p := Patrol.new()
	p.voyage()
	var h := Helm.new(cfg)
	h.touch=true
	h.layout(SIZE)
	var button: Vector2 = h.buttons.fire[0]
	var stick: Vector2 = h.buttons.stick[0]
	h.collect(tap(1,button,true),SIZE)
	h.collect(tap(3,stick,true),SIZE)
	var move := InputEventScreenDrag.new()
	move.index=3
	move.position=stick+Vector2.UP*74
	h.collect(move,SIZE)
	move.index=1
	move.position=button+Vector2(18,0)
	move.relative=Vector2(318,819) # A stale delta from the other contact.
	h.collect(move,SIZE)
	h.poll(p,STEP)
	expect((h.keys & p.FIRE)!=0 and h.gait.y<-.9 and h.view.x>.05 and h.view.x<0.24 and absf(h.view.y)<0.073,"two-thumb movement and aim")
	h.collect(tap(3,stick,false),SIZE)
	h.collect(tap(1,button,false),SIZE)
	h.poll(p,STEP)
	expect(h.keys==0 and h.gait==Vector2.ZERO,"all touches released")
	h.collect(tap(4,button,true),SIZE)
	h.collect(tap(4,button,false),SIZE)
	h.poll(p,STEP)
	expect((h.keys & p.FIRE)!=0,"brief touch survives until tick")
	h.poll(p,STEP)
	expect(h.keys==0 and h.collect(tap(2,h.buttons.pause[0],true),SIZE),"touch pause")
	h.touch=false
	h.axis(JOY_AXIS_LEFT_X,0.07)
	h.poll(p,STEP)
	expect(h.gait == Vector2.ZERO,"stick dead zone")
	h.axis(JOY_AXIS_LEFT_X,-0.91)
	h.axis(JOY_AXIS_TRIGGER_LEFT,1)
	h.poll(p,STEP)
	expect(h.gait.x<-.8 and (h.keys & p.RETURN)!=0,"gamepad trigger and stick")
	h.clear()
	cfg.fixed_field=true
	h.keyboard(KEY_Q,true)
	h.keyboard(KEY_Q,false)
	h.poll(p,STEP)
	expect((h.keys & p.RETURN)!=0,"field latch")
	h.keyboard(KEY_Q,true)
	h.poll(p,STEP)
	expect(h.keys==0,"release latch")
	h.keyboard(KEY_RIGHT,true)
	h.keyboard(KEY_UP,true)
	h.poll(p,STEP)
	expect(h.view.x>0 and h.view.y<0,"keyboard aim")
	h.clear()
	h.poll(p,STEP)
	expect(h.keys==0 and h.view==Vector2.ZERO and h.gait==Vector2.ZERO,"focus loss clears input")

func _initialize() -> void:
	movement()
	pulse()
	persistence()
	device()
	print("PRIEHRADA contract ",bad==0," ",count," checks ",bad," failures")
	quit(0 if bad==0 else 1)
