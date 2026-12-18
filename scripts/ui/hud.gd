extends CanvasLayer

const TEX_HEART_FULL := preload("res://assets/ui/heart_full.png")
const TEX_HEART_EMPTY := preload("res://assets/ui/heart_empty.png")

@onready var hearts_box: HBoxContainer = $Margin/TopBar/LeftBox/HeartsBox
@onready var area_label: Label = $Margin/TopBar/CenterBox/AreaLabel
@onready var score_label: Label = $Margin/TopBar/RightBox/ScoreLabel
@onready var mute_btn: Button = $Margin/TopBar/RightBox/MuteButton
@onready var pause_btn: Button = $Margin/TopBar/RightBox/PauseButton
@onready var status_label: Label = $StatusPopup
@onready var pause_overlay: Control = $PauseOverlay
@onready var game_over_overlay: Control = $GameOverOverlay

var _status_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_overlay.visible = false
	game_over_overlay.visible = false
	status_label.modulate.a = 0.0

	GameManager.lives_changed.connect(_on_lives_changed)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.status_message.connect(_on_status_message)
	GameManager.game_over.connect(_on_game_over)

	mute_btn.pressed.connect(_on_mute_pressed)
	pause_btn.pressed.connect(_toggle_pause)
	$PauseOverlay/Center/Panel/VBox/ResumeBtn.pressed.connect(_toggle_pause)
	$PauseOverlay/Center/Panel/VBox/RetryBtn.pressed.connect(func():
		get_tree().paused = false
		GameManager.retry_current_stage()
	)
	$PauseOverlay/Center/Panel/VBox/MenuBtn.pressed.connect(func():
		get_tree().paused = false
		GameManager.go_to_scene(GameManager.SCENE_MAIN_MENU)
	)

	$GameOverOverlay/Center/Panel/VBox/RetryBtn.pressed.connect(func():
		GameManager.retry_current_stage()
	)
	$GameOverOverlay/Center/Panel/VBox/MenuBtn.pressed.connect(func():
		GameManager.go_to_scene(GameManager.SCENE_MAIN_MENU)
	)

	_refresh_hearts(GameManager.lives, GameManager.max_lives)
	_on_score_changed(GameManager.score)
	_update_mute_text()


func set_area_title(title: String) -> void:
	if area_label:
		area_label.text = title


func _on_lives_changed(new_lives: int, max_lives: int) -> void:
	_refresh_hearts(new_lives, max_lives)


func _refresh_hearts(current: int, maximum: int) -> void:
	for c in hearts_box.get_children():
		c.queue_free()
	for i in range(maximum):
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(32, 32)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.texture = TEX_HEART_FULL if i < current else TEX_HEART_EMPTY
		hearts_box.add_child(icon)


func _on_score_changed(new_score: int) -> void:
	score_label.text = "Skor: %d" % new_score


func _on_status_message(text: String, col: Color) -> void:
	status_label.text = text
	status_label.modulate = col
	status_label.modulate.a = 1.0
	if _status_tween and _status_tween.is_valid():
		_status_tween.kill()
	_status_tween = create_tween()
	_status_tween.tween_interval(1.1)
	_status_tween.tween_property(status_label, "modulate:a", 0.0, 0.5)


func _on_game_over() -> void:
	game_over_overlay.visible = true
	$GameOverOverlay/Center/Panel/VBox/ScoreSummary.text = "Skor Terkumpul: %d" % GameManager.score
	get_tree().paused = true


func _toggle_pause() -> void:
	if GameManager.is_game_over:
		return
	var next_paused := not get_tree().paused
	get_tree().paused = next_paused
	pause_overlay.visible = next_paused


func _on_mute_pressed() -> void:
	AudioManager.toggle_mute()
	_update_mute_text()


func _update_mute_text() -> void:
	mute_btn.text = "Suara: Off" if AudioManager.is_muted else "Suara: On"
