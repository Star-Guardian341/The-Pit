extends RefCounted
const INK = "140f18"

func rect(c,x,y,w,h,col):
	c.draw_rect(Rect2(round(x),round(y),ceil(w),ceil(h)),Color(col))

func plate(c,x,y,w,h,col):
	var tone = Color(col)
	rect(c,x-2,y,w+4,h,INK)
	rect(c,x,y-2,w,h+4,INK)
	rect(c,x,y,w,h,tone.darkened(0.39))
	rect(c,x+2,y,w-3,h-3,tone)
	rect(c,x+3,y,w-5,2,tone.lightened(0.32))
	rect(c,x+w-4,y+2,2,h-5,tone.lightened(0.14))

func segment(c,k,w,h,p,far):
	var x = -round(w/2)
	var y = -round(h/2)
	var cloth = Color(p.cloth)
	var skin = Color(p.skin)
	var hair = Color(p.hair) if p.age<59 else Color("beb1a0")
	if far: c.modulate = Color("a49baf")
	match k:
		"head":
			plate(c,x,y,w,h,skin)
			rect(c,10,-1,5,6,skin)
			rect(c,1,-2,10,2,"512f24")
			rect(c,5,0,3,3,INK)
			rect(c,4,8,6,2,"633124")
			if p.scar: rect(c,2,-5,2,12,"ac4633")
			if p.style!=0:
				plate(c,-13,-16,25,8,hair)
				rect(c,-14,-10,9,12+p.style*4,hair)
				rect(c,-8,-9,9,5,hair)
				if p.style==2: plate(c,-18,-9,7,26,hair)
			if p.beard:
				rect(c,-6,6,18,10,hair)
				rect(c,-3,15,11,4,hair.darkened(0.2))
				rect(c,5,8,6,2,INK)
			rect(c,-8,0,5,6,skin)
		"hip","waist","chest":
			plate(c,x-1,y-1,w+2,h+3,cloth)
			rect(c,x+5,y+2,4,h,cloth.darkened(0.18))
			if k=="hip":
				rect(c,x-3,y,w+6,7,"462925")
				rect(c,3,y,8,6,"b7904d")
			if k=="chest":
				rect(c,0,y,10,6,skin.darkened(0.25))
				for j in 3: rect(c,2,y+6+j*4,6,2,"513728")
		"arm": plate(c,x-1,y-1,w+2,h+2,cloth)
		"sleeve":
			plate(c,x,y,w,h,skin)
			plate(c,x-2,y+h-6,w+4,6,"635b54")
		"hand": plate(c,x,y,w,h,skin)
		"thigh": plate(c,x,y,w,h,"604638")
		"shin":
			plate(c,x,y,w,h,"433032")
			rect(c,x-1,y+4,w+2,4,"79513b")
		"boot": plate(c,x,y,w,h,"392831")

func guard(c,x,ground,facing,walk,reach,scroll):
	c.draw_set_transform(Vector2(x,ground),0,Vector2(facing,1))
	var steel = "77818e"
	var dark = "404353"
	var red = "932e31"
	for s in [-1,1]:
		var leg = s*(13+walk*9)
		plate(c,leg-8,-55,16,36,dark)
		plate(c,leg-9,-31,18,25,steel)
		plate(c,leg-10,-10,26,9,"39282a")
		plate(c,leg-9,-34,19,10,"535865")
	var y = -int(abs(walk)*4)
	c.draw_set_transform(Vector2(x,ground+y),0,Vector2(facing,1))
	# Cape, split tabard, mail and brass trim.
	plate(c,-30,-97,29,76,"511e2a")
	plate(c,-22,-102,46,53,dark)
	for j in 8:
		for i in 6: rect(c,-19+i*7+j%2*3,-96+j*6,4,2,"737481")
	plate(c,-10,-101,26,61,red)
	rect(c,2,-94,4,25,"efb65f")
	rect(c,-4,-87,16,4,"efb65f")
	plate(c,-23,-67,47,8,"4e3030")
	plate(c,2,-68,10,9,"c58e49")
	plate(c,-20,-107,41,9,"ab3830")
	# Sallet with deep visor and ventilation slots.
	plate(c,-16,-134,33,27,steel)
	plate(c,-10,-139,21,8,steel)
	plate(c,-20,-129,43,7,"586170")
	rect(c,-4,-122,23,7,INK)
	rect(c,4,-120,4,2,"ffc479")
	rect(c,15,-120,3,2,"ffc479")
	plate(c,-4,-114,24,10,steel)
	for i in 4: rect(c,i*5,-112,2,6,INK)
	rect(c,-2,-139,5,17,"d3ac71")
	rect(c,-6,-148,9,9,red)
	rect(c,-19,-151,20,7,"c34b38")
	rect(c,-25,-148,10,12,red)
	plate(c,-29,-98,18,38,dark)
	plate(c,-34,-103,26,18,steel)
	plate(c,-33,-89,25,6,"bd904d")
	plate(c,-30,-74,18,16,steel)
	if reach!=null:
		var end = Vector2((reach.x-x)*facing,reach.y-ground-y)
		for i in 8:
			var a = Vector2(18,-91).lerp(end,i/7.0)
			plate(c,a.x-8,a.y-8,16,16,steel if i>3 else dark)
	else:
		plate(c,18,-95,16,36,dark)
		plate(c,14,-102,24,17,steel)
		if scroll>0:
			plate(c,28,-83,30,scroll*36+3,"d6af72")
			for i in int(scroll*4): rect(c,32,-78+i*7,19,2,"79543c")
			plate(c,24,-87,38,5,"f4d099")
			plate(c,24,-82+scroll*36,38,5,"e2ba79")
		else:
			plate(c,33,-154,5,149,"745039")
			plate(c,24,-75,17,16,steel)
			c.draw_colored_polygon(PackedVector2Array([Vector2(24,-150),Vector2(35,-182),Vector2(47,-150),Vector2(35,-140)]),Color("94969b"))
			rect(c,34,-166,3,21,"e7d4ae")
	c.draw_set_transform(Vector2.ZERO)

func obstacle_at_link(c,pos):
	c.draw_set_transform(pos)
	obstacle(c,"link",Vector2(10,22))
	c.draw_set_transform(Vector2.ZERO)

func skull(c,x,y):
	plate(c,x,y,18,14,"bdae8c")
	rect(c,x+3,y+6,5,5,INK)
	rect(c,x+12,y+6,5,5,INK)
	for i in 3: rect(c,x+5+4*i,y+13,3,5,"cfba90")

func spike(c,poly):
	c.draw_colored_polygon(poly,Color("754b3f"))
	c.draw_line(poly[0],poly[2],Color("e5ba88"),2)
	c.draw_line(poly[1],poly[2],Color("372934"),3)

func obstacle(c,k,size):
	var r = size.x
	var x = -r/2
	var y = -size.y/2
	match k:
		"wall": return
		"gear","wheel","pendulum":
			var center = Vector2.ZERO
			if k=="pendulum":
				plate(c,-6,0,12,166,"55404a")
				plate(c,-13,-13,26,26,"967055")
				center.y = 166
			for i in 12:
				c.draw_set_transform(center,i*TAU/12)
				if k=="wheel":
					spike(c,PackedVector2Array([Vector2(r-8,-13),Vector2(r-8,13),Vector2(r+21,0)]))
				elif k=="gear": plate(c,r-7,-9,25,18,"92543d")
			c.draw_set_transform(center)
			for ring in [[1.02,INK],[0.98,"cf9161"],[0.93,"784334"],[0.77,"30222b"],[0.69,"17151e"]]:
				c.draw_circle(Vector2.ZERO,r*ring[0],Color(ring[1]))
			for i in 8:
				c.draw_set_transform(center,i*TAU/8)
				plate(c,0,-6,r*0.76,12,"684438")
				rect(c,r*0.84,-3,5,6,"e9b574")
			c.draw_set_transform(center)
			plate(c,-14,-14,28,28,"be8054")
			plate(c,-7,-7,14,14,"42363c")
		"link":
			plate(c,-6,-10,12,20,"817368")
			rect(c,-2,-6,4,12,INK)
			rect(c,-2,6,4,10,"a39180")
		"beam":
			plate(c,x,y,r,size.y,"875035")
			for i in int(r/24): rect(c,x+i*24,y+5+i%3*4,21,3,"573127")
			for i in 4: plate(c,x+18+i*(r-50)/3,y-2,12,24,"534451")
		"bars":
			for i in 3: plate(c,x,y+8*i,r,5,"86523c")
			for i in int(r/42): plate(c,x+8+42*i,y-2,8,26,"7b6961")
		_:
			var n = int(r/46)
			for i in n:
				plate(c,x+i*r/n,y,r/n-1,size.y,"534854" if i%2 else "62545b")
				rect(c,x+i*r/n+5,y+7,10,3,"817075")
