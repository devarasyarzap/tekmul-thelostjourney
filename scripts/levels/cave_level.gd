extends Node2D

const TEX_GUA_2 := preload("res://assets/backgrounds/Gua 2_ lorong harta.png")
const TEX_GUA_3 := preload("res://assets/backgrounds/Gua 3_ kolam bawah tanah.png")

@onready var player: CharacterBody2D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var portal: Area2D = $CaveExitPortal


func _ready() -> void:
	GameManager.current_stage_path = GameManager.SCENE_CAVE
	GameManager.is_game_over = false
	AudioManager.play_bgm("cave")
	player.set_camera_limits(5120)

	var is_pool := GameManager.selected_cave_branch == "kolam_bawah_tanah"
	var bg_tex: Texture2D = TEX_GUA_3 if is_pool else TEX_GUA_2
	var area_name := "Gua: Kolam Bawah Tanah" if is_pool else "Gua: Lorong Harta"
	hud.set_area_title(area_name)

	for child in $Backgrounds.get_children():
		if child is Sprite2D:
			child.texture = bg_tex
			child.position.y = 330.0 if is_pool else 302.0

	var plat_theme := "cave_kolam" if is_pool else "cave_harta"
	for plat in $Platforms.get_children():
		if plat.has_method("set_theme_style"):
			plat.set_theme_style(plat_theme)

	var stal_type := "stalaktit_kolam" if is_pool else "stalaktit_harta"
	for obs in $Obstacles.get_children():
		if obs.has_method("set_obstacle_type") and obs.obstacle_type in ["stalaktit_harta", "stalaktit_kolam"]:
			obs.set_obstacle_type(stal_type)

	$StoneBridge.visible = is_pool
	portal.portal_reached.connect(_on_exit_reached)

	var fade := $FadeOverlay as ColorRect
	if fade:
		fade.color = Color(0, 0, 0, 1)
		var tw := create_tween()
		tw.tween_property(fade, "color:a", 0.0, 0.45)


func _on_exit_reached(_portal_type: String) -> void:
	player.can_move = false
	AudioManager.play_sfx("door_open")
	var tw := create_tween()
	tw.tween_property($FadeOverlay, "color:a", 1.0, 0.5)
	await tw.finished
	GameManager.go_to_scene(GameManager.SCENE_FOREST_2)
