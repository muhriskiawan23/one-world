extends SceneTree
const Clock = preload("res://scripts/world_clock.gd")
const Terrain = preload("res://scripts/terrain.gd")
var failures := 0
func check(value: bool, label: String) -> void:
	if not value:
		printerr("FAIL: "+label)
		failures += 1
	else:
		print("PASS: "+label)
func _initialize() -> void:
	var clock := Clock.new(1000)
	check(clock.day(1000)==0,"Genesis day zero")
	check(clock.day(4600)==1,"One real hour equals one game day")
	check(clock.day(4600+7*86400)==169,"Seven offline days advance 168 game days")
	check(clock.day(1000)==169,"Clock regression does not reverse history")
	var restored := Clock.new(1000,4600+7*86400)
	check(restored.day(1000)==169,"Restore preserves monotonic history")
	var terrain := Terrain.new()
	var terrain2 := Terrain.new()
	check(terrain.height_at(17,-46)==terrain2.height_at(17,-46),"Deterministic terrain")
	check(terrain.chunk_at(Vector3(-1,0,-1))==Vector2i(-1,-1),"Negative coordinate chunks")
	check(terrain.chunk_at(Vector3(48,0,0))==Vector2i(1,0),"Chunk boundary")
	terrain.free()
	terrain2.free()
	quit(1 if failures else 0)
