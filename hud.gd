extends Node2D
var game
var art
var serif = SystemFont.new()
var bold = SystemFont.new()
var body = SystemFont.new()
var zones = []
const GOLD = "e5bd75"
const CREAM = "f9e4b7"
const INK = "392117"
const RUST = "842f20"

func setup(g):
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	game = g
	art = g.art
	process_mode = Node.PROCESS_MODE_ALWAYS
	serif.font_names = ["Georgia","Cambria","DejaVu Serif"]
	bold.font_names = serif.font_names
	bold.font_weight = 700
	body.font_names = ["Segoe UI","Verdana","DejaVu Sans"]

func label(s,x,y,size,col,width=-1,font=null):
	if not font: font = serif
	var align = HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*0.5)
	draw_string(font,Vector2.ZERO,str(s),align,width*2,size*2,Color(col))
	draw_set_transform(Vector2.ZERO)

func line(x,y,w,col):
	art.rect(self,x,y,w,1,col)

func diamond(x,y,r,col):
	draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r)]),Color(col))

func button(id,s,x,y,w,h,col="29222a",key="",size=15):
	var box = Rect2(x,y,w,h)
	zones.append([box,id])
	var hot = box.has_point(get_local_mouse_position())
	art.rect(self,x-2,y-2,w+4,h+6,"09080d")
	art.rect(self,x,y,w,h,"efc47f" if hot else "967248")
	art.rect(self,x+1,y+1,w-2,h-2,"1c1218")
	var fill = Color(col).lightened(0.12 if hot else 0)
	art.rect(self,x+3,y+3,w-6,h-6,fill.darkened(0.19))
	art.rect(self,x+3,y+3,w-6,h*0.52,fill)
	line(x+4,y+3,w-8,fill.lightened(0.3))
	var offset = 0
	if key!="":
		art.rect(self,x+16,y+h/2-11,22,22,"e8c58c")
		art.rect(self,x+17,y+h/2-10,20,20,fill.darkened(0.48))
		label(key,x+16,y+h/2+5,14,CREAM,22,bold)
		offset = 31
	label(s,x+offset,y+h/2+size*0.35,size,CREAM,w-offset,bold)

func _draw():
	if not game: return
	zones.clear()
	if game.mode in ["fall","replay"]:
		art.rect(self,15,14,285,43,"100d16e8")
		var depth = max(0,(game.rig.center().y-354)/50)
		label(("REPLAY" if game.mode=="replay" else "DESCENT")+"    %03d m    /    %d hits"%[depth,game.contacts],29,42,17,GOLD,-1,bold)
		button("skip","SPACE   Skip",794,16,145,36)
	else:
		header()
		if game.mode in ["judge","read"]: paper()
		elif game.mode=="enter": label("Bringing in the accused…",18,508,17,CREAM,440)
		elif game.mode in ["throw","leave"]:
			label("To the pit." if game.mode=="throw" else "Mercy granted.",18,470,26,GOLD,440,bold)
	if game.panel!="": menu()
	var inside = false
	for z in zones:
		if z[0].has_point(get_local_mouse_position()): inside = true
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if inside else Input.CURSOR_ARROW)

func header():
	art.rect(self,0,0,960,56,"100e16f7")
	line(0,55,960,"92623c")
	line(0,52,960,"402c2a")
	# Brass scales
	art.rect(self,43,11,3,32,GOLD)
	art.rect(self,26,18,37,2,GOLD)
	art.rect(self,34,42,21,2,GOLD)
	diamond(44,12,4,GOLD)
	for x in [28,60]:
		for s in [-1,1]: draw_line(Vector2(x,19),Vector2(x+s*8,33),Color(GOLD),1)
		art.rect(self,x-9,32,18,3,GOLD)
		art.rect(self,x-5,35,10,2,GOLD)
	label("THE PIT",83,39,31,CREAM,-1,bold)
	diamond(265,28,4,"a57d50")
	label("Case  %04d"%(int(game.stats.judged)+int(game.mode not in ["throw","leave"])),286,34,17,GOLD)
	if not game.previous.is_empty() and game.mode=="judge": button("replay","R   Replay",470,11,112,34)
	button("stats","Statistics",636,11,110,34)
	button("settings","Settings",756,11,100,34)
	button("pause","II",866,11,68,34)

func paper():
	var f = game.scroll
	var x = 516
	var w = 397
	var y = 83
	var h = 338*f
	art.rect(self,x-5,y+6,w+14,h+11,"0c0911b0")
	art.rect(self,x-2,y,w+4,h,"6c4029")
	art.rect(self,x,y,w,h,"dfbd82")
	for j in 12:
		art.rect(self,x+j*2,y,w-j*4,h,Color("e9cc94").darkened((12-j)*0.009))
	var rand = RandomNumberGenerator.new()
	rand.seed = 94
	for i in 650:
		art.rect(self,x+rand.randi_range(0,w-6),y+rand.randf()*h,rand.randi_range(1,6),rand.randi_range(1,3),"76391a11")
	for xx in [x+9,x+w-9]:
		art.rect(self,xx,y,1,h,"a47848")
	for yy in [y,y+h]:
		art.plate(self,x-13,yy-6,w+26,12,"bb8348")
		art.rect(self,x-10,yy-4,w+20,4,"e3bc79")
		for xx in [x-18,x+w+8]: art.plate(self,xx,yy-8,10,16,"915535")
	if game.mode!="judge": return
	var p = game.person
	label("C R I M I N A L   R E C O R D",x,111,12,RUST,w,bold)
	label(p.name,x,141,27,INK,w,bold)
	label("%s   /   %d years   /   %s"%[p.sex,p.age,p.job],x,162,15,INK,w,body)
	label("%s   •   %s   •   %s"%[p.history,p.mood,["Thin","Average","Muscular","Heavy"][p.body]],x,182,14,INK,w,body)
	line(539,195,350,"986738")
	diamond(714,195,4,RUST)
	label("CHARGES",541,216,13,RUST,-1,bold)
	var py = 237
	for offense in p.charges:
		diamond(546,py-5,3,RUST)
		label(offense,557,py,14,INK,-1,body)
		py+=19
	line(539,327,350,"ad804f")
	label("CLERK’S NOTE",541,349,13,RUST,-1,bold)
	draw_set_transform(Vector2(541,370),0,Vector2.ONE*0.5)
	draw_multiline_string(serif,Vector2.ZERO,p.note,HORIZONTAL_ALIGNMENT_LEFT,682,30,3,Color(INK))
	draw_set_transform(Vector2.ZERO)
	# Embossed seal
	for ring in [[20,"803220"],[17,"b34029"],[14,"83231e"],[12,"9e3021"]]:
		draw_circle(Vector2(870,124),ring[0],Color(ring[1]))
	label("III",851,130,15,"ed9761",38,bold)
	button("spare","SPARE",511,449,194,59,"286041","A",22)
	button("pit","THE PIT",724,449,194,59,"90232b","D",22)
	art.rect(self,31,399,414,106,"100e16f7")
	for yy in [399,504]: line(31,yy,414,"9b7046")
	diamond(238,399,5,GOLD)
	label(p.name,31,427,16,GOLD,414,bold)
	draw_set_transform(Vector2(48,456),0,Vector2.ONE*0.5)
	draw_multiline_string(serif,Vector2.ZERO,"“"+p.line+"”",HORIZONTAL_ALIGNMENT_CENTER,760,38,2,Color(CREAM))
	draw_set_transform(Vector2.ZERO)

func menu():
	zones.clear()
	art.rect(self,0,0,960,540,"060611cf")
	art.plate(self,240,40,480,460,"38292a")
	art.rect(self,245,45,470,450,"19161e")
	label({"settings":"Settings","stats":"Lifetime ledger","pause":"Court adjourned"}[game.panel],240,95,27,GOLD,480,bold)
	line(282,111,396,"895b3c")
	var s = game.stats
	match game.panel:
		"pause":
			button("stats","Statistics",338,158,284,47)
			button("settings","Settings",338,221,284,47)
			button("quit","Save and quit",338,284,284,47)
			label("A   Spare      D   The Pit      R   Replay",240,373,16,CREAM,480)
			label("Space   Skip      Esc   Pause",240,398,16,CREAM,480)
		"settings":
			var y = 159
			for k in ["sound","music"]:
				label(k.capitalize(),301,y+25,19,CREAM)
				button(k+"-","−",463,y,42,37)
				label("%d%%"%round(s[k]*100),506,y+26,19,GOLD,84)
				button(k+"+","+",592,y,42,37)
				y+=70
			label("A   Spare      D   The Pit      R   Replay",240,341,16,CREAM,480)
			label("Space   Skip      Esc   Pause",240,370,16,CREAM,480)
		"stats":
			var frequent = "None"
			for k in s.counts:
				if s.counts[k]>s.counts.get(frequent,0): frequent=k
			var rows = {"Prisoners judged":s.judged,"Spared":s.spared,"Executed":s.executed,"Innocent executed":s.innocent,"Guilty released":s.released,"Mercy":"%.1f%%"%(100.0*s.spared/max(1,s.judged)),"Longest fall":"%.2f s"%s.longest,"Most collisions":s.most,"Hardest impact":"%.1f m/s"%s.hardest,"Distance fallen":"%.1f m"%s.distance,"Obstacles destroyed":s.broken}
			var y = 136
			for k in rows:
				label(k,293,y,16,CREAM)
				label(str(rows[k]),544,y,16,GOLD,120,bold)
				y+=22
			label("Most common charge",240,393,15,GOLD,480,bold)
			label(frequent,240,415,15,CREAM,480)
	button("resume","Resume",368,439,224,40,"434037")

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for z in zones:
			if z[0].has_point(get_local_mouse_position()):
				action(z[1])
				return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			action("pause" if game.panel=="" else "resume")
		elif game.panel=="":
			match event.keycode:
				KEY_A: action("spare")
				KEY_D: action("pit")
				KEY_SPACE: action("skip")
				KEY_R: action("replay")

func action(id):
	match id:
		"pause","stats","settings": game.menu(id)
		"resume": game.menu("")
		"spare": game.judge(false)
		"pit": game.judge(true)
		"skip": game.skip()
		"replay": game.replay()
		"quit":
			game.save()
			get_tree().quit()
		_:
			var k = id.left(-1)
			game.stats[k] = clamp(game.stats[k]+(0.1 if id.ends_with("+") else -0.1),0,1)
			game.sound.refresh()
			game.sound.play("metal")
	queue_redraw()
