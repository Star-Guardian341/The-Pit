extends Node2D

const Rig = preload("res://rig.gd")
const Shaft = preload("res://shaft.gd")
const SAVE = "user://pit_court_ledger_v1.json"
var art = preload("res://art.gd").new()
var docket = preload("res://docket.gd").new()
var bg = preload("res://dungeon.gd").new()
var sound = preload("res://sound.gd").new()
var ui = preload("res://hud.gd").new()
var rig
var shaft
var person
var mode = "enter"
var panel = ""
var elapsed = 0.0
var clock = 0.0
var camera = Vector2(480,270)
var shake = 0.0
var slow = 0.0
var guards = [155.0,368.0]
var walk = 0.0
var scroll = 0.0
var grip = false
var particles = []
var splash = {}
var stats = {"judged":0,"spared":0,"executed":0,"innocent":0,"released":0,"longest":0.0,"most":0,"hardest":0.0,"distance":0.0,"broken":0,"counts":{},"bones":[],"sound":0.75,"music":0.45,"seed":0}
var fx = Node2D.new()
var previous = {}
var tape = []
var saved_case
var replay_index = 0
var contacts = 0
var last_hit = -1.0
var low_point = 0.0
var jam = 0.0
var landed = -1.0
var saved_path = SAVE
var rng = RandomNumberGenerator.new()

func _ready():
	if "--test" in OS.get_cmdline_user_args(): saved_path = "res://.test-ledger.json"
	if saved_path==SAVE: load_stats()
	if stats.seed==0: stats.seed = randi_range(1,2000000000)
	start_game()

func load_stats():
	if FileAccess.file_exists(saved_path):
		var data = JSON.parse_string(FileAccess.get_file_as_string(saved_path))
		if data is Dictionary: stats.merge(data,true)

func start_game():
	add_child(bg)
	bg.build(art)
	add_child(sound)
	sound.setup(stats)
	var canvas = CanvasLayer.new()
	add_child(canvas)
	canvas.scale = Vector2.ONE*2
	canvas.add_child(ui)
	ui.setup(self)
	add_child(fx)
	fx.z_index = 10
	fx.draw.connect(effects.bind(fx))
	new_case()
	update_camera(0)

func save():
	var file = FileAccess.open(saved_path,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(stats))
		file.close()
	else: push_warning("Could not write the court ledger.")

func new_case():
	person = docket.make(int(stats.seed))
	setup_case(person)
	change("enter")
	escort(0)
	save()

func setup_case(p):
	if rig:
		rig.queue_free()
		shaft.queue_free()
	rig = Rig.new()
	shaft = Shaft.new()
	add_child(shaft)
	shaft.build(p.id,art)
	add_child(rig)
	rig.build(p,art)
	rig.impact.connect(on_impact)
	camera = Vector2(480,270)
	scroll = 0
	grip = false
	walk = 0
	guards = [155.0,368.0]
	particles.clear()
	splash = {}
	shake = 0
	slow = 0
	Engine.time_scale = 1

func change(state):
	mode = state
	elapsed = 0

func escort(f):
	var dx = (f-1)*440
	guards = [155+dx,368+dx]
	walk = sin(elapsed*13)
	rig.pose(Vector2(262+dx,354),elapsed*13,1,0)

func judge(execute):
	if mode!="judge" or panel!="": return
	stats.judged+=1
	stats.seed = (int(stats.seed)*48271)%2147483647
	for crime in person.charges:
		stats.counts[crime] = stats.counts.get(crime,0)+1
	scroll = 0
	if execute:
		stats.executed+=1
		if not person.guilty: stats.innocent+=1
		change("throw")
		sound.play("metal")
	else:
		stats.spared+=1
		if person.guilty: stats.released+=1
		change("leave")
		sound.play("paper")
	save()

func throw_pose():
	var close = smoothstep(0,0.39,elapsed)
	var t = clamp((elapsed-0.43)/0.70,0.0,1.0)
	var swing = t*t
	guards = [155+close*57+swing*172,368-close*57+swing*141]
	grip = elapsed>0.32
	if elapsed<0.32:
		rig.pose(Vector2(262,354),0,0,0)
	elif rig.grips.is_empty():
		rig.prepare_grip()
	elif elapsed>=0.43:
		rig.lift_by_hands(t)
	if elapsed>=1.13:
		change("fall")
		shaft.start()
		rng.seed = person.id+27
		rig.release(Vector2(rng.randf_range(488,624),rng.randf_range(-315,-199))/pow(rig.weight,0.24),rng.randf_range(2.3,5.6))
		grip = false
		tape = []
		contacts = 0
		last_hit = -1
		landed = -1
		low_point = 354
		jam = 0
		sound.play("cry")

func on_impact(speed,pos,b):
	if mode!="fall": return
	if b.get_meta("kind","")=="bed" and splash.is_empty():
		splash = {"at":elapsed,"point":pos,"power":clamp(speed/1100.0,0.65,1.25)}
		sound.play("metal",0.65)
		shake = 6
	var broken = shaft.fracture(b)
	var wood = broken and b.get_meta("kind")=="beam"
	if broken:
		stats.broken+=1
		stats.bones.append([pos.x,8502+int(pos.y)%32,0])
		sound.play("wood" if wood else "hit")
	if (elapsed-last_hit<0.105 or speed<145) and not broken: return
	contacts+=1
	last_hit = elapsed
	stats.hardest = max(stats.hardest,speed/50)
	shake = clamp(speed/175,0.6,7.0)
	if speed>1030 and slow<=0:
		slow = 0.14
		Engine.time_scale = 0.48
	if not broken: sound.play("hit" if not b is RigidBody2D else "metal",clamp(speed/900,0.2,1))
	for i in (23 if broken else 11):
		particles.append([pos,Vector2(randf_range(-156,156),randf_range(-243,6)),randf_range(0.26,0.66),wood])

func record():
	var poses = PackedVector3Array()
	for b in rig.parts+shaft.moving: poses.append(Vector3(b.position.x,b.position.y,b.rotation))
	var intact = 0
	for b in shaft.fragile: intact = (intact<<1)+int(b.visible)
	tape.append([poses,intact,contacts,shake,elapsed])

func fall(dt):
	shaft.step(elapsed)
	var pos = rig.center()
	if pos.y>low_point+12:
		low_point = pos.y
		jam = 0
	else: jam+=dt
	if jam>0.86 and pos.y<8400:
		# A counterweight gives lodged bodies a kick toward the open shaft.
		var push = Vector2(490 if pos.x<770 else -490,-320)
		for b in rig.parts: b.apply_central_impulse(push*b.mass)
		sound.play("metal")
		jam = 0
	if pos.y>8440 and landed<0: landed = elapsed
	if Engine.get_physics_frames()%2==0: record()
	if (landed>=0 and elapsed-landed>1.0) or elapsed>24: finish()

func finish():
	if mode=="fall":
		record()
		previous = {"person":person,"frames":tape,"splash":splash}
		stats.distance+=max(0,low_point-354)/50.0
		stats.longest=max(stats.longest,landed if landed>=0 else elapsed)
		stats.most=max(stats.most,contacts)
		stats.bones.append([clamp(rig.center().x,502,1038),8491-randi_range(0,26),1])
		while stats.bones.size()>140: stats.bones.pop_front()
		new_case()
	elif mode=="replay":
		person = saved_case
		setup_case(person)
		escort(1)
		change("judge")
		scroll = 1

func replay():
	if mode!="judge" or previous.is_empty(): return
	saved_case = person
	person = previous.person
	setup_case(person)
	shaft.freeze_all()
	guards = [384,452]
	change("replay")
	replay_index = 0
	contacts = 0
	show_frame()

func show_frame():
	var f = previous.frames[replay_index]
	if splash.is_empty() and not previous.splash.is_empty() and f[4]>=previous.splash.at:
		splash = previous.splash
		sound.play("metal",0.65)
	var i = 0
	for b in rig.parts+shaft.moving:
		var v = f[0][i]
		b.position = Vector2(v.x,v.y)
		b.rotation = v.z
		i+=1
	var mask = f[1]
	for j in range(shaft.fragile.size()-1,-1,-1):
		shaft.fragile[j].visible = bool(mask&1)
		mask >>= 1
	if f[2]>contacts: sound.play("hit",0.55)
	contacts = f[2]
	shake = f[3]

func skip():
	match mode:
		"fall","replay": finish()
		"enter","read":
			escort(1)
			scroll = 1
			change("judge")
		"leave": new_case()

func _physics_process(dt):
	if panel!="": return
	elapsed+=dt
	clock+=dt
	if slow>0:
		slow-=dt
		if slow<=0: Engine.time_scale = 1
	match mode:
		"enter","leave":
			var f = min(1,elapsed/1.75)
			escort(1-f if mode=="leave" else f)
			if int(elapsed*4)!=int((elapsed-dt)*4): sound.play("step")
			if f>=1:
				if mode=="leave": new_case()
				else:
					sound.play("paper")
					change("read")
		"read","judge":
			walk = 0
			scroll = smoothstep(0,0.54,elapsed) if mode=="read" else 1
			rig.pose(Vector2(262,354+sin(clock*3)),0,0,0)
			if mode=="read" and elapsed>0.65: change("judge")
		"throw": throw_pose()
		"fall": fall(dt)
		"replay":
			replay_index = int(elapsed*60)
			if replay_index>=previous.frames.size(): finish()
			else: show_frame()
	for p in particles:
		p[0]+=p[1]*dt
		p[1].y+=780*dt
		p[2]-=dt
	while particles.size()>0 and particles[0][2]<=0: particles.pop_front()
	update_camera(dt)

func update_camera(dt):
	if mode in ["fall","replay"]:
		var pos = rig.center()
		var target = Vector2(770,clamp(pos.y+117,270,8370))
		camera = camera.lerp(target,1-exp(-dt*9))
	shake = max(0,shake-dt*32)
	var offset = Vector2(randf_range(-shake,shake),randf_range(-shake,shake))
	get_viewport().canvas_transform = Transform2D(0,Vector2(2,2),0,(Vector2(480,270)-camera+offset).round()*2)

func _process(_dt):
	if panel=="": bg.animate(clock,camera.y)
	sound.wind(mode in ["fall","replay"] and panel=="")
	queue_redraw()
	fx.queue_redraw()
	ui.queue_redraw()

func _draw():
	for sprite in bg.lights:
		if abs(sprite.position.y-camera.y)<360: bg.flame(self,sprite.position,clock)
	if camera.y<700:
		for i in 2:
			var target = rig.parts[6+i*6].position if grip else null
			art.guard(self,guards[i],354,1 if i==0 else -1,walk,target,scroll if i==0 else 0)
	for bone in stats.bones:
		if abs(camera.y-bone[1])>290: continue
		if bone[2]==1: art.skull(self,bone[0],bone[1])
		else: art.rect(self,bone[0],bone[1],13,5,"975d3b")

func effects(c):
	for p in particles:
		if p[2]>0: art.rect(c,p[0].x,p[0].y,9 if p[3] else 4,3,"d3914e" if p[3] else "baaba1")
	if not splash.is_empty():
		var t = previous.frames[replay_index][4] if mode=="replay" else elapsed
		bed_impact(c,t-splash.at)

# Use the recorded contact time so the spray follows slow motion and replay.
func bed_impact(c,t):
	var point = splash.point
	var power = splash.power
	for tip in shaft.bed_tips:
		var distance = abs(tip.x-point.x)
		if distance>min(72*power,12+t*560): continue
		var length = min(Shaft.FLOOR-tip.y,10+t*75,58-distance*0.55)
		var end = tip+Vector2.DOWN*length
		var width = length*9/(Shaft.FLOOR-tip.y)
		c.draw_colored_polygon(PackedVector2Array([tip,end-Vector2(width,0),end+Vector2(width,0)]),Color("84162a"))
		art.rect(c,tip.x-2,tip.y,3,length*0.68,"d53334")
		art.rect(c,end.x-2,end.y,4,5,"a31e29")
	if t>0.82: return
	var spray = RandomNumberGenerator.new()
	spray.seed = person.id
	for i in 48:
		var velocity = Vector2(spray.randf_range(-225,225),spray.randf_range(-430,-105))*power
		var p = point+velocity*t+Vector2.DOWN*620*t*t
		var size = spray.randi_range(2,6)
		if p.y>Shaft.FLOOR or p.x<Shaft.LEFT or p.x>Shaft.RIGHT: continue
		var color = ["ff5141","dc242c","ab1025","8d1526"][i%4]
		art.rect(c,p.x,p.y,size,size+max(0,5-t*23),color)

func menu(value):
	panel = value
	get_tree().paused = panel!=""
	if panel=="": save()
