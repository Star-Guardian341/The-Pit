extends SceneTree

var game
func _initialize():
	call_deferred("run")

func key(code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game.ui._input(event)

func shot(path):
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test"+path+".png")

func run():
	if not "--test" in OS.get_cmdline_user_args():
		quit(1)
		return
	seed(721)
	game = preload("res://Court.tscn").instantiate()
	root.add_child(game)
	await create_timer(2.6).timeout
	assert(game.mode=="judge")
	await shot("court")
	key(KEY_ESCAPE)
	assert(paused)
	key(KEY_ESCAPE)
	key(KEY_A)
	await create_timer(2.0).timeout
	key(KEY_SPACE)
	assert(game.mode=="judge" and game.stats.spared==1)
	key(KEY_D)
	await create_timer(0.98).timeout
	await shot("lift")
	await create_timer(0.24).timeout
	print("Release ",game.rig.center()," velocity ",game.rig.parts[0].linear_velocity)
	await shot("release")
	await create_timer(2.68).timeout
	await shot("shaft")
	var fps = []
	var previous_second = 0
	var seen = false
	while game.mode=="fall":
		if not seen and not game.splash.is_empty() and game.elapsed-game.splash.at>0.2:
			seen = true
			await shot("impact")
		if int(game.elapsed)>previous_second:
			previous_second = int(game.elapsed)
			fps.append(Engine.get_frames_per_second())
		await process_frame
	print("FPS samples ",fps)
	assert(seen and game.splash.is_empty())
	print("Fall ",game.stats.longest," hits ",game.stats.most," distance ",game.stats.distance," speed ",game.stats.hardest)
	assert(game.stats.distance>155 and game.stats.hardest<60)
	key(KEY_SPACE)
	var id = game.person.id
	key(KEY_R)
	await create_timer(0.5).timeout
	assert(game.mode=="replay")
	key(KEY_SPACE)
	assert(game.mode=="judge" and game.person.id==id and game.stats.judged==2)
	key(KEY_R)
	await create_timer(0.15).timeout
	var replayed = false
	while game.mode=="replay":
		if not game.splash.is_empty(): replayed = true
		await process_frame
	assert(replayed and game.splash.is_empty())
	assert(game.mode=="judge" and game.person.id==id and game.stats.judged==2)
	game.menu("settings")
	game.ui.action("music-")
	assert(is_equal_approx(game.stats.music,0.35))
	game.menu("stats")
	await process_frame
	await shot("stats")
	key(KEY_ESCAPE)
	key(KEY_D)
	await create_timer(1.4).timeout
	key(KEY_SPACE)
	assert(game.mode=="enter" and game.stats.executed==2)
	assert(JSON.parse_string(FileAccess.get_file_as_string(game.saved_path)).judged==3)
	var pending = game.person.id
	game.stats.seed = 1
	game.stats.judged = 0
	game.load_stats()
	assert(game.stats.judged==3 and game.stats.seed==pending)
	print("Smoke passed")
	game.queue_free()
	await create_timer(0.35).timeout
	quit()
