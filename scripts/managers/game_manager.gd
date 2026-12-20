extends Node

signal lives_changed(new_lives: int, max_lives: int)
signal score_changed(new_score: int)
signal status_message(text: String, color: Color)
signal game_over

const INITIAL_LIVES: int = 3
const MAX_LIVES: int = 5

const SCENE_MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const SCENE_OPENING_CUTSCENE := "res://scenes/cutscenes/opening_cutscene.tscn"
const SCENE_FOREST_1 := "res://scenes/levels/forest_1.tscn"
const SCENE_CAVE := "res://scenes/levels/cave_level.tscn"
const SCENE_FOREST_2 := "res://scenes/levels/forest_2.tscn"
const SCENE_ENDING_CUTSCENE := "res://scenes/cutscenes/ending_cutscene.tscn"

var lives: int = INITIAL_LIVES
var max_lives: int = MAX_LIVES
var score: int = 0
var chosen_character: String = "cewe"
var selected_cave_branch: String = "lorong_harta"
var current_stage_path: String = SCENE_FOREST_1
var is_game_over: bool = false


func start_new_game() -> void:
	lives = INITIAL_LIVES
	score = 0
	is_game_over = false
	selected_cave_branch = "lorong_harta"
	current_stage_path = SCENE_FOREST_1
	emit_signal("lives_changed", lives, max_lives)
	emit_signal("score_changed", score)
	go_to_scene(SCENE_OPENING_CUTSCENE)


func retry_current_stage() -> void:
	lives = INITIAL_LIVES
	is_game_over = false
	emit_signal("lives_changed", lives, max_lives)
	go_to_scene(current_stage_path)


func go_to_scene(path: String) -> void:
	if path in [SCENE_FOREST_1, SCENE_CAVE, SCENE_FOREST_2]:
		current_stage_path = path
	get_tree().paused = false
	get_tree().change_scene_to_file(path)


func take_damage(amount: int = 1) -> bool:
	if is_game_over:
		return false
	lives = maxi(0, lives - amount)
	emit_signal("lives_changed", lives, max_lives)
	AudioManager.play_sfx("hurt")
	emit_signal("status_message", "-%d Nyawa!" % amount, Color(1.0, 0.35, 0.35))
	if lives <= 0:
		is_game_over = true
		emit_signal("game_over")
	return true


func heal_life(amount: int = 1) -> bool:
	if is_game_over:
		return false
	if lives < max_lives:
		lives = mini(max_lives, lives + amount)
		score += 25
		emit_signal("lives_changed", lives, max_lives)
		emit_signal("score_changed", score)
		AudioManager.play_sfx("heal")
		emit_signal("status_message", "+%d Nyawa Pulih!" % amount, Color(0.35, 1.0, 0.55))
	else:
		score += 50
		emit_signal("score_changed", score)
		AudioManager.play_sfx("collect")
		emit_signal("status_message", "Nyawa Penuh! +50 Poin", Color(0.45, 0.9, 1.0))
	return true


func add_score(points: int) -> void:
	score += points
	emit_signal("score_changed", score)
	AudioManager.play_sfx("collect")
	emit_signal("status_message", "+%d Poin" % points, Color(0.55, 0.92, 1.0))


func get_character_texture() -> Texture2D:
	if chosen_character == "cowo":
		return load("res://assets/characters/cowo berdiri.png")
	return load("res://assets/characters/cewe berdiri.png")


func get_character_poses() -> Dictionary:
	var p := "cowo" if chosen_character == "cowo" else "cewe"
	return {
		"idle": load("res://assets/characters/%s berdiri.png" % p),
		"run1": load("res://assets/characters/%s.png" % p),
		"run2": load("res://assets/characters/%s kaki kanan.png" % p),
		"jump": load("res://assets/characters/%s loncat.png" % p),
		"duck": load("res://assets/characters/%s nunduk.png" % p),
	}


func get_character_display_name() -> String:
	return "Raka" if chosen_character == "cowo" else "Lira"
