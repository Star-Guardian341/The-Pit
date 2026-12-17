extends Node2D

var art
var lights = []
var glow
var rng = RandomNumberGenerator.new()

func build(painter):
	art = painter
	z_index = -10
	glow = GradientTexture2D.new()
	glow.width = 128
	glow.height = 128
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5,0.5)
	glow.fill_to = Vector2(1,0.5)
	glow.gradient = Gradient.new()
	glow.gradient.offsets = PackedFloat32Array([0,0.2,0.6,1])
	glow.gradient.colors = PackedColorArray([Color("ffb64b"),Color("ec691b9c"),Color("ce42152f"),Color("ab300000")])
	for i in 17:
		var panel = Node2D.new()
		panel.position.y = i*540
		add_child(panel)
		panel.draw.connect(paint.bind(panel,i))
		if i==0:
			for x in [84,430,897]: torch(Vector2(x,195))
		else:
			torch(Vector2(556 if i%2 else 984,540*i+220))
			torch(Vector2(968 if i%2 else 570,540*i+504))

func torch(pos):
	var sprite = Sprite2D.new()
	sprite.position = pos
	sprite.texture = glow
	sprite.material = CanvasItemMaterial.new()
	sprite.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	sprite.z_index = 2
	add_child(sprite)
	lights.append(sprite)

func animate(t,cy):
	for sprite in lights:
		if abs(sprite.position.y-cy)>520: continue
		var f = sin(t*17+sprite.position.x)+cos(t*22+sprite.position.y)
		sprite.scale = Vector2.ONE*(3.4+0.14*f)
		sprite.modulate.a = 0.85+f*0.07

func flame(c,pos,t):
	var x = pos.x
	var y = pos.y
	art.plate(c,x-4,y+7,8,36,"5c3629")
	art.plate(c,x-12,y+5,24,10,"53434a")
	for i in range(-4,5):
		var h = (5-abs(i))*6+sin(t*17+i*7+x)*6+cos(t*12+i)*5
		art.rect(c,x+i*3,y-h,4,h+6,"ef591c")
		art.rect(c,x+i*3,y-h*0.67,4,h*0.67+5,"ffb12c")
		if abs(i)<3: art.rect(c,x+i*3,y-h*0.42,4,h*0.42+4,"fff7a1")
		var rise = fmod(t*39+(i+4)*28,90)
		art.rect(c,x+i*3+sin(i+t*2)*6,y-rise-8,2,3,Color(1,0.62,0.19,1-rise/90))

func masonry(c,x,y,w,rows,unit,h,light):
	for row in rows:
		var xx = x
		while xx<x+w:
			var width = min(x+w-xx,rng.randi_range(unit/2,unit*5/4))
			if x+w-xx-width<20: width=x+w-xx
			var yy = y+row*h
			var v = rng.randf_range(0.65,1.2)*light
			var col = Color("514956")*Color(v,v,v)
			art.rect(c,xx+1,yy+2,width-2,h-3,col.darkened(0.35))
			art.rect(c,xx+2,yy+2,width-5,h-7,col)
			art.rect(c,xx+4,yy+2,width-9,2,col.lightened(0.065))
			for j in 6:
				art.rect(c,xx+rng.randi_range(3,width-12),yy+rng.randi_range(6,h-9),rng.randi_range(3,10),3,col.darkened(rng.randf_range(0.06,0.22)))
			xx+=width

func paint(c,index):
	rng.seed = 115+index
	art.rect(c,0,0,1280,540,"100f19")
	masonry(c,0,0,1280,15,74,36,0.48 if index==0 else 0.33)
	if index==0:
		# Recessed arch and iron portcullis.
		c.draw_circle(Vector2(256,211),102,Color("0d0d16"))
		art.rect(c,154,209,204,150,"0d0d16")
		for i in range(-4,5):
			var start = 210-sqrt(10000-i*i*441)
			art.plate(c,252+i*21,start,8,354-start,"312c36")
		for y in [195,263,323]:
			art.plate(c,151,y,210,10,"352d34")
			for j in 9: art.rect(c,169+j*21,y+3,4,4,"795548")
		for i in 17:
			c.draw_set_transform(Vector2(256,211),(i-8)*PI/17)
			art.plate(c,-11,-132,22,34,"524754" if i%2 else "463d48")
		c.draw_set_transform(Vector2.ZERO)
		for x in [124,358]:
			masonry(c,x,201,32,5,38,32,1.05)
			art.plate(c,x-4,191,40,14,"66545a")
		for x in [12,472,1058]:
			masonry(c,x,0,54,10,52,36,0.89)
			for y in [65,80,313]: art.plate(c,x-6,y,66,14,"65535a")
		for x in [106,404,547,585,920]:
			for j in int(5+x%7):
				art.obstacle_at_link(c,Vector2(x,20*j))
		masonry(c,0,354,470,6,82,34,0.72)
		for i in 10: art.plate(c,i*47,354,46,17,"78625b")
		for i in 5: art.plate(c,423,373+i*35,46,34,"564852")
		art.skull(c,52,336)
		art.skull(c,449,336)
		for i in 32: art.rect(c,rng.randi_range(0,465),rng.randi_range(349,354),rng.randi_range(2,10),3,"a5896a")
	else:
		for x in [280,1070]:
			masonry(c,x,0,190,15,77,36,0.79)
			for j in 15: art.plate(c,x+(144 if x==280 else 0),j*36,46,34,"514454")
		for x in [520,1020]:
			for j in 27: art.obstacle_at_link(c,Vector2(x,j*20))
		for j in 6:
			var a = rng.randi_range(510,1000)
			art.rect(c,a,0,6,rng.randi_range(90,480),"14131d")
