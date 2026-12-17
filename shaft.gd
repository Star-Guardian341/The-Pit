extends Node2D

const LEFT = 470
const RIGHT = 1070
const FLOOR = 8540
var moving = []
var fragile = []
var bed_tips = []
var layout = []
var rng = RandomNumberGenerator.new()
var artist
var running = false

func build(seed_value,painter):
	rng.seed = seed_value
	artist = painter
	block("wall",Vector2(370,4450),Vector2(200,8192))
	block("wall",Vector2(1170,4450),Vector2(200,8192))
	block("bed",Vector2(770,FLOOR+28),Vector2(600,56))
	for x in range(480,1070,20):
		spike(Vector2(x,FLOOR),Vector2(0,-rng.randi_range(25,64)))
	var bag = []
	var side = 1
	for y in range(720,FLOOR-240,330):
		if bag.is_empty():
			bag = ["gear","wheel","beam","ledge","bars","pendulum","rubble","chain","spikes","chute"]
		var kind = bag.pop_at(rng.randi_range(0,bag.size()-1))
		layout.append(kind)
		if rng.randf()<0.83: side *= -1
		var edge = Vector2(LEFT if side==1 else RIGHT,y+rng.randi_range(-42,42))
		var reach = rng.randi_range(166,302)
		match kind:
			"wheel","gear":
				rotor(kind,edge+Vector2(side*rng.randi_range(82,215),0),rng.randi_range(57,96),side)
			"pendulum":
				rotor(kind,edge+Vector2(side*227,-132),48,side)
			"chain":
				chain(edge+Vector2(side*rng.randi_range(150,373),-110))
			"spikes":
				for i in 7:
					spike(edge+Vector2(0,i*29-85),Vector2(side*rng.randi_range(89,162),85))
			"chute":
				for s in [-1,1]:
					ramp("ledge",Vector2(LEFT if s==1 else RIGHT,y),s,292,0.79,45)
			"beam","rubble":
				ramp(kind,edge,side,rng.randi_range(420,563),0.07,20 if kind=="beam" else 30)
			_:
				ramp(kind,edge,side,reach,0.63,22 if kind=="bars" else 54)

func ramp(kind,edge,side,length,angle,h):
	var v = Vector2(side*cos(angle),sin(angle))
	var b = block(kind,edge+v*(length*0.5-16),Vector2(length,h),side*angle)
	if kind in ["beam","rubble"]: fragile.append(b)

func block(kind,pos,size,angle=0.0):
	var b = StaticBody2D.new()
	add_child(b)
	b.position = pos
	b.rotation = angle
	b.set_meta("kind",kind)
	box(b,size)
	b.draw.connect(artist.obstacle.bind(b,kind,size))
	return b

func box(body,size,offset=Vector2.ZERO,angle=0.0):
	var c = CollisionShape2D.new()
	c.shape = RectangleShape2D.new()
	c.shape.size = size
	c.position = offset
	c.rotation = angle
	body.add_child(c)

func spike(base,v):
	var b = StaticBody2D.new()
	add_child(b)
	b.position = base
	if base.y==FLOOR:
		b.set_meta("kind","bed")
		bed_tips.append(base+v)
	var poly = CollisionPolygon2D.new()
	var w = Vector2(10,0) if v.x==0 else Vector2(0,13)
	poly.polygon = PackedVector2Array([-w,w,v])
	b.add_child(poly)
	b.draw.connect(artist.spike.bind(b,poly.polygon))

func rotor(kind,pos,r,side):
	var b = AnimatableBody2D.new()
	b.sync_to_physics = false
	add_child(b)
	b.position = pos
	var c = CollisionShape2D.new()
	c.shape = CircleShape2D.new()
	c.shape.radius = r
	b.add_child(c)
	if kind=="pendulum":
		c.position.y = 166
		box(b,Vector2(10,166),Vector2(0,83))
	else:
		for i in 12:
			var a = i*TAU/12
			box(b,Vector2(26,13),Vector2(r+5,0).rotated(a),a)
	b.draw.connect(artist.obstacle.bind(b,kind,Vector2(r,r)))
	b.set_meta("kind",kind)
	b.set_meta("rate",side*rng.randf_range(1.4,2.9))
	moving.append(b)

func chain(pos):
	var prev = StaticBody2D.new()
	add_child(prev)
	prev.position = pos
	for i in 9:
		var b = RigidBody2D.new()
		add_child(b)
		b.position = pos+Vector2(0,11+i*22)
		b.mass = 1.7
		b.collision_mask = 2
		b.freeze = true
		box(b,Vector2(10,22))
		b.draw.connect(artist.obstacle.bind(b,"link",Vector2(10,22)))
		moving.append(b)
		prev.force_update_transform()
		b.force_update_transform()
		var pin = PinJoint2D.new()
		add_child(pin)
		pin.position = b.position-Vector2(0,11)
		pin.force_update_transform()
		pin.node_a = pin.get_path_to(prev)
		pin.node_b = pin.get_path_to(b)
		prev = b

func start():
	running = true
	for b in moving:
		if b is RigidBody2D:
			b.freeze = false
			b.linear_velocity.x = rng.randf_range(-90,90)

func step(t):
	if not running: return
	for b in moving:
		if b is AnimatableBody2D:
			var a = t*b.get_meta("rate")
			b.rotation = sin(a)*1.07 if b.get_meta("kind")=="pendulum" else a

func fracture(b):
	if b in fragile and b.visible:
		b.hide()
		b.set_deferred("collision_layer",0)
		return true
	return false

func freeze_all():
	running = false
	for b in moving:
		if b is RigidBody2D: b.freeze = true
