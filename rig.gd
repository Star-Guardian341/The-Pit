extends Node2D

signal impact(speed, point, surface)
var parts = []
var links = []
var profile
var active = false
var weight
var breadth
var artist
var grips = []
var held = false

func prepare_grip():
	for index in [6,12]:
		var anchor = AnimatableBody2D.new()
		anchor.sync_to_physics = false
		add_child(anchor)
		anchor.position = parts[index].position
		grips.append([anchor,anchor.position,parts[index]])

func lift_by_hands(t):
	if not held:
		held = true
		launch(Vector2.ZERO,0)
		for g in grips:
			var pin = PinJoint2D.new()
			g[0].add_child(pin)
			pin.node_a = pin.get_path_to(g[0])
			pin.node_b = pin.get_path_to(g[2])
	# The guards pull back, then accelerate up and out over the lip.
	for i in 2:
		var g = grips[i]
		var side = 1 if i==1 else -1
		g[0].position = g[1]+Vector2(212*t*t-16*sin(t*PI)+side*11*t,-87*t*t-18*sin(t*PI))

func release(velocity,spin):
	for g in grips: g[0].free()
	grips.clear()
	held = false
	for b in parts:
		var r = b.position-parts[0].position
		b.linear_velocity = b.linear_velocity.lerp(velocity+Vector2(-r.y,r.x)*spin,0.84)
		b.angular_velocity = lerp(b.angular_velocity,spin,0.84)


# Each segment runs along its local Y axis. Offsets are in parent space.
func build(person, painter):
	profile = person
	artist = painter
	breadth = [0.82,1.0,1.18,1.34][person.body]
	weight = [0.76,1.0,1.28,1.51][person.body]
	bone("hip",-1,Vector2.ZERO,26*breadth,14,8,0,0,4)
	bone("waist",0,Vector2(0,-6),24*breadth,14,7,-25,25,4)
	bone("chest",1,Vector2(0,-7),32*breadth,22,13,-32,30,5)
	bone("head",2,Vector2(0,-11),23,26,5,-47,52,6)
	for side in [-1,1]:
		var z = 1 if side < 0 else 7
		var i = parts.size()
		bone("arm",2,Vector2(side*9*breadth,-6),10*breadth,18,2,-155,155,z)
		bone("sleeve",i,Vector2(0,9),9,17,1.4,-146,6,z)
		bone("hand",i+1,Vector2(0,8.5),9,10,0.6,-60,55,z)
		bone("thigh",0,Vector2(side*7,3),13*breadth,22,6,-106,39,z-1)
		bone("shin",i+3,Vector2(0,11),11,21,3,-5,138,z-1)
		bone("boot",i+4,Vector2(0,10.5),18,9,1,-32,39,z-1)
	pose(Vector2.ZERO,0,0,0)

func bone(kind,parent,offset,w,h,m,lo,hi,z):
	var b = RigidBody2D.new()
	add_child(b)
	b.freeze = true
	b.mass = m*weight
	b.linear_damp = 1.04 / sqrt(weight)
	b.angular_damp = 1.65
	b.collision_layer = 2
	b.collision_mask = 1
	b.continuous_cd = RigidBody2D.CCD_MODE_CAST_SHAPE
	b.physics_material_override = PhysicsMaterial.new()
	b.physics_material_override.friction = 0.32
	b.physics_material_override.bounce = 0.16
	b.contact_monitor = true
	b.max_contacts_reported = 3
	b.body_entered.connect(hit.bind(b))
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(w,h)
	b.add_child(shape)
	b.z_index = z
	b.draw.connect(artist.segment.bind(b,kind,w,h,profile,z<4))
	parts.append(b)
	var pivot = Vector2(-4 if kind=="boot" else 0,h*0.5 if parts.size()<=4 else -h*0.5)
	links.append([parent,offset,pivot,deg_to_rad(lo),deg_to_rad(hi)])

func pose(feet,phase,stride,lift):
	parts[0].position = feet-Vector2(0,55+abs(sin(phase))*3*stride)
	parts[0].rotation = lift*0.22
	for i in range(1,parts.size()):
		var l = links[i]
		var p = parts[l[0]]
		var a = 0.0
		if i>=4:
			var s = -1 if i<10 else 1
			var walk = s*sin(phase)*stride
			a = [-0.25*s-0.54*walk-lift*s*0.66,-0.43-0.3*lift,0,-0.12*s+0.55*walk,0.08+max(0.0,-s*cos(phase))*0.55*stride+lift*0.63,-0.18][(i-4)%6]
		elif i==2: a = 0.12
		elif i==3: a = 0.13-lift*0.4
		var b = parts[i]
		b.rotation = p.rotation+a
		b.position = p.position+l[1].rotated(p.rotation)-l[2].rotated(b.rotation)

func launch(velocity,spin):
	for i in parts.size():
		var b = parts[i]
		b.force_update_transform()
		b.freeze = false
		var r = b.position-parts[0].position
		b.linear_velocity = velocity+Vector2(-r.y,r.x)*spin
		b.angular_velocity = spin
		if i==0: continue
		var l = links[i]
		var j = PinJoint2D.new()
		add_child(j)
		j.position = b.position+l[2].rotated(b.rotation)
		j.force_update_transform()
		j.node_a = j.get_path_to(parts[l[0]])
		j.node_b = j.get_path_to(b)
		j.bias = 0.21
	active = true

func _physics_process(_dt):
	if not active: return
	# Relative angular stops with inertia-weighted correction and soft tissue damping.
	for i in range(1,parts.size()):
		var l = links[i]
		var b = parts[i]
		var p = parts[l[0]]
		var a = wrapf(b.rotation-p.rotation,-PI,PI)
		var err = a-clamp(a,l[3],l[4])
		var rel = b.angular_velocity-p.angular_velocity
		var delta = clamp(err*24+rel*(0.48 if abs(err)>0.01 else 0.026),-18,18)
		var f = p.mass/(p.mass+b.mass)
		b.angular_velocity = clamp(b.angular_velocity-delta*f,-24,24)
		p.angular_velocity += delta*(1-f)

func hit(surface,b):
	if active and not held: impact.emit(b.linear_velocity.length(),b.position,surface)

func center():
	return parts[1].position
