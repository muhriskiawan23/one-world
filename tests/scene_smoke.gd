extends SceneTree
## Real scene integration. Run only with isolated user data, never an official world.
var failures := 0

func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: " + label)
	else:
		printerr("FAIL: " + label)
		failures += 1

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene := load("res://scenes/genesis.tscn") as PackedScene
	if scene == null:
		printerr("FAIL: main scene could not load")
		quit(1)
		return
	var lab = scene.instantiate()
	root.add_child(lab)
	await process_frame
	check(is_instance_valid(lab.player) and lab.player.camera.current, "Player and active camera")
	check(lab.terrain.chunks.size() == 25, "Initial 25 chunks")
	var check_box := lab.find_child("NoticeAcknowledgement", true, false) as CheckBox
	var enter := lab.find_child("EnterLab", true, false) as Button
	if check_box == null or enter == null:
		printerr("FAIL: first entry notice absent; use fresh test user directory")
		quit(1)
		return
	check(not lab.player.enabled and enter.disabled, "Input blocked before acknowledgement")
	enter.pressed.emit()
	check(not lab.player.enabled, "Programmatic press cannot bypass acknowledgement")
	check_box.button_pressed = true
	check(not enter.disabled, "Acknowledgement enables entry")
	enter.pressed.emit()
	await process_frame
	check(lab.accepted and lab.player.enabled, "Entry enables movement")
	for i in range(90):
		await physics_frame
	check(lab.player.is_on_floor(), "Character settles on terrain collision")
	var start: Vector3 = lab.player.position
	Input.action_press("move_forward")
	for i in range(45):
		await physics_frame
	Input.action_release("move_forward")
	check(lab.player.position.distance_to(start) > 0.5, "Character responds to movement")
	lab.player.set_touch_direction(Vector2.RIGHT, true)
	lab.player.set_touch_direction(Vector2.RIGHT, true)
	check(lab.player.touch_directions.size() == 1, "Touch press is idempotent")
	lab.player.set_touch_direction(Vector2.RIGHT, false)
	check(lab.player.touch_directions.is_empty(), "Touch release clears movement")
	var old_yaw: float = lab.player.yaw
	lab.player.look(Vector2(40, 0))
	check(not is_equal_approx(lab.player.yaw, old_yaw), "Camera responds to look")
	# Explicit lab-only streaming test, not a player teleport feature.
	lab.terrain.stream(Vector3(480, 0, 480))
	check(lab.terrain.chunks.size() == 25 and lab.terrain.chunks.has(Vector2i(10, 10)), "Streaming window shifts without unbounded chunk count")
	lab._save_state()
	var state: Dictionary = lab._load_state()
	check(state.get("notice_v1", false) == true and state.has("last_seen"), "Acknowledgement and clock persisted")
	lab.queue_free()
	await process_frame
	print("SCENE_SMOKE_COMPLETE failures=%d" % failures)
	quit(1 if failures else 0)
