extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var white_door: Area2D = $WhiteDoorPortal


func _ready() -> void:
	GameManager.current_stage_path = GameManager.SCENE_FOREST_2
	GameManager.is_game_over = false
	AudioManager.play_bgm("forest")
	hud.set_area_title("Hutan Malam Bulan — Menuju Pintu Putih")
	player.set_camera_limits(5760)

	white_door.portal_reached.connect(_on_white_door_reached)

	var fade := $DarkFadeIn as ColorRect
	if fade:
		fade.color = Color(0, 0, 0, 1)
		var tw := create_tween()
		tw.tween_property(fade, "color:a", 0.0, 0.45)


func _on_white_door_reached(_portal_type: String) -> void:
	player.can_move = false
	AudioManager.play_sfx("victory")
	var tw := create_tween()
	tw.tween_property($WhiteFadeLayer/WhiteFade, "color:a", 1.0, 0.75)
	await tw.finished
	GameManager.go_to_scene(GameManager.SCENE_ENDING_CUTSCENE)
