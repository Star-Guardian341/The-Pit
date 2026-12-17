extends SceneTree
# Run only with -- --test to keep the player's ledger separate.
func _initialize():
	call_deferred("run")

func run():
	if "--test" not in OS.get_cmdline_user_args():
		quit(1)
		return
	seed(91247)
	var game = preload("res://Court.tscn").instantiate()
	root.add_child(game)
	for i in 24:
		await create_timer(0.15).timeout
		game.skip()
		game.judge(true)
		await create_timer(1.3).timeout
		var peak = 0.0
		while game.mode=="fall":
			peak = max(peak,game.rig.parts[0].linear_velocity.length())
			await process_frame
		var end = game.previous.frames.back()
		var center = end[0][1]
		print(i," ",snapped(end[4],0.01),"s  ",center," peak ",int(peak))
		if center.y<8400 or peak>3000 or center.x<450 or center.x>1090:
			push_error("Fall out of bounds")
	game.queue_free()
	await create_timer(0.2).timeout
	quit()
