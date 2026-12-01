extends Node3D
const Terrain = preload("res://scripts/terrain.gd")
const Player = preload("res://scripts/player.gd")
const Clock = preload("res://scripts/world_clock.gd")
const SAVE_PATH := "user://genesis_lab_v1.json"
var terrain := Terrain.new()
var player := Player.new()
var clock: Clock
var sun := DirectionalLight3D.new()
var world_environment := WorldEnvironment.new()
var status := Label.new()
var overlay := CanvasLayer.new()
var last_chunk := Vector2i(999999,999999)
var save_elapsed := 0.0
var accepted := false
var water := MeshInstance3D.new()

func _ready() -> void:
	_bind("move_forward",KEY_W)
	_bind("move_back",KEY_S)
	_bind("move_left",KEY_A)
	_bind("move_right",KEY_D)
	_bind("jump",KEY_SPACE)
	_bind("run",KEY_SHIFT)
	var state := _load_state()
	var now := int(Time.get_unix_time_from_system())
	var epoch := int(state.get("epoch",now-1200))
	clock = Clock.new(epoch,int(state.get("last_seen",epoch)))
	add_child(terrain)
	var spawn := Vector3(0,terrain.height_at(0,0)+1,0)
	var pos := spawn
	var saved = state.get("position",[])
	if saved is Array and saved.size() == 3:
		if _numeric(saved[0]) and _numeric(saved[1]) and _numeric(saved[2]):
			pos = Vector3(float(saved[0]),float(saved[1]),float(saved[2]))
			if not pos.is_finite() or absf(pos.x)>100000 or absf(pos.z)>100000 or absf(pos.y)>200:
				pos = spawn
	terrain.stream(pos)
	add_child(player)
	player.position = pos
	last_chunk = terrain.chunk_at(pos)
	_setup_environment()
	_setup_ui()
	accepted = bool(state.get("notice_v1",false))
	if accepted:
		player.enabled = true
	else:
		_show_notice()
	_save_state()

func _numeric(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))

func _bind(action: String,key: Key) -> void:
	if InputMap.has_action(action): return
	InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action,event)

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("588dba")
	sky_mat.sky_horizon_color = Color("d0e8e3")
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c8d9ee")
	env.ambient_light_energy = 0.45
	world_environment.environment = env
	add_child(world_environment)
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-50,-35,0)
	add_child(sun)
	var plane := PlaneMesh.new()
	plane.size = Vector2(300,300)
	water.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("458ca8")
	mat.roughness = 0.35
	water.material_override = mat
	add_child(water)

func _setup_ui() -> void:
	add_child(overlay)
	var panel := PanelContainer.new()
	panel.position = Vector2(18,18)
	overlay.add_child(panel)
	status.add_theme_font_size_override("font_size",20)
	panel.add_child(status)
	var controls := Control.new()
	overlay.add_child(controls)
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Directional touch buttons also usable with mouse. Right-side drag rotates camera.
	_touch_button(controls,"▲",Vector2(90,-185),Vector2(0,-1))
	_touch_button(controls,"◀",Vector2(20,-115),Vector2(-1,0))
	_touch_button(controls,"▼",Vector2(90,-115),Vector2(0,1))
	_touch_button(controls,"▶",Vector2(160,-115),Vector2(1,0))
	var jump := Button.new()
	jump.text = "JUMP"
	controls.add_child(jump)
	jump.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	jump.offset_left = -130
	jump.offset_top = -115
	jump.offset_right = -25
	jump.offset_bottom = -43
	jump.button_down.connect(func(): player.touch_jump=true)

func _touch_button(parent: Control,label: String,offset: Vector2,dir: Vector2) -> void:
	var b := Button.new()
	b.text = label
	parent.add_child(b)
	b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	b.offset_left = offset.x
	b.offset_top = offset.y
	b.offset_right = offset.x+64
	b.offset_bottom = offset.y+64
	b.button_down.connect(func(): player.set_touch_direction(dir, true))
	b.button_up.connect(func(): player.set_touch_direction(dir, false))

func _show_notice() -> void:
	var modal := CanvasLayer.new()
	modal.name = "FirstEntryNotice"
	modal.layer = 10
	add_child(modal)
	var bg := ColorRect.new()
	bg.color = Color(0.04,0.09,0.10,0.97)
	modal.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	bg.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(540,0)
	box.add_theme_constant_override("separation",18)
	center.add_child(box)
	var title := Label.new()
	title.text = "O N E  W O R L D\nOne World. Infinite Lives."
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",32)
	box.add_child(title)
	var notice := Label.new()
	notice.text = "Your future is yours to decide.\nThe official world will continue while you are offline.\nTime passes, people live, and history changes.\nEvery choice has consequences. Character death is permanent.\nYou do not need to play every day.\n\nDEVELOPMENT LAB — local terrain test; no Google login or live world yet."
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(notice)
	var check := CheckBox.new()
	check.name = "NoticeAcknowledgement"
	check.text = "I understand / Saya memahami"
	box.add_child(check)
	var begin := Button.new()
	begin.name = "EnterLab"
	begin.text = "Enter development world"
	begin.disabled = true
	box.add_child(begin)
	check.toggled.connect(func(value: bool): begin.disabled = not value)
	begin.pressed.connect(func():
		if not check.button_pressed: return
		accepted = true
		player.enabled = true
		modal.queue_free()
		_save_state()
	)

func _process(delta: float) -> void:
	if clock == null: return
	var now := int(Time.get_unix_time_from_system())
	var fraction: float = clock.day_fraction(now)
	var daylight := maxf(0.0,sin((fraction-0.25)*TAU))
	sun.rotation_degrees.x = -fraction*360.0+90.0
	sun.light_energy = 0.12+daylight*1.0
	world_environment.environment.ambient_light_energy = 0.16+daylight*0.45
	var hour := floori(fraction*24)
	var minute := floori(fmod(fraction*1440.0,60.0))
	status.text = "ONE WORLD | GENESIS LAB\nDay %d  %02d:%02d  |  Region test\nWASD / touch • Right drag • Space" % [clock.day(now),hour,minute]
	var key := terrain.chunk_at(player.position)
	if key != last_chunk:
		terrain.stream(player.position)
		last_chunk = key
	water.position = Vector3(player.position.x,Terrain.WATER,player.position.z)
	if player.position.y < -40:
		player.position = Vector3(player.position.x,terrain.height_at(player.position.x,player.position.z)+2,player.position.z)
		player.velocity = Vector3.ZERO
	save_elapsed += delta
	if save_elapsed >= 10.0:
		save_elapsed = 0.0
		_save_state()

func _load_state() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH): return {}
	var value = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if value is Dictionary and value.get("schema",0)==1:
		return value
	return {}

func _save_state() -> void:
	if clock == null: return
	clock.game_seconds(int(Time.get_unix_time_from_system()))
	var p := player.position
	var state := {"schema":1,"epoch":clock.epoch_unix,"last_seen":clock.last_real_unix,"notice_v1":accepted,"position":[p.x,p.y,p.z]}
	var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(state))
		file.close()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_state()
