extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var cave_quiz: CanvasLayer = $CaveQuizOverlay
@onready var portal: Area2D = $CaveGatePortal


func _ready() -> void:
	GameManager.current_stage_path = GameManager.SCENE_FOREST_1
	GameManager.is_game_over = false
	AudioManager.play_bgm("forest")
	hud.set_area_title("Hutan 1: Hutan Pinus Berkabut")
	player.set_camera_limits(5120)

	portal.portal_reached.connect(_on_cave_gate_reached)
	cave_quiz.quiz_completed.connect(_on_quiz_completed)

	var fade := $FadeOverlay as ColorRect
	if fade:
		fade.color = Color(0, 0, 0, 1)
		var ftw := create_tween()
		ftw.tween_property(fade, "color:a", 0.0, 0.45)

	var monster := $IntroMonster as Sprite2D
	if monster:
		var tw := create_tween()
		tw.tween_interval(1.2)
		tw.tween_property(monster, "modulate:a", 0.0, 1.4)
		tw.tween_callback(monster.queue_free)


func _on_cave_gate_reached(_portal_type: String) -> void:
	player.can_move = false
	cave_quiz.open_quiz()


func _on_quiz_completed(chosen_branch: String) -> void:
	GameManager.selected_cave_branch = chosen_branch
	GameManager.go_to_scene(GameManager.SCENE_CAVE)
