extends SceneTree

const Isolate = preload("res://tests/isolate_guard.gd")
func _initialize() -> void:
	if not Isolate.require_sandbox("quit_smoke"):
		return
	call_deferred("run")

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.request_quit()
	game.request_quit() # 连续关闭只执行一次。
	await create_timer(0.1).timeout
	if game.state != "quitting" or game.audio != null:
		push_error("退出状态/音频清理失败")
		quit(1)
		return
	print("PASS: graceful exit; double close is idempotent; audio stopped")
