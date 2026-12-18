extends Control

@onready var white_flash: ColorRect = $WhiteFlash
@onready var eyelid_top: ColorRect = $EyelidTop
@onready var eyelid_bottom: ColorRect = $EyelidBottom
@onready var dialog_panel: PanelContainer = $DialogPanel
@onready var speaker_label: Label = $DialogPanel/Margin/VBox/Speaker
@onready var dialog_label: Label = $DialogPanel/Margin/VBox/DialogText
@onready var next_btn: Button = $DialogPanel/Margin/VBox/BottomRow/NextButton
@onready var victory_overlay: Control = $VictoryOverlay
@onready var stats_label: Label = $VictoryOverlay/Center/Panel/VBox/StatsLabel

var _step: int = 0
var _busy: bool = false


func _ready() -> void:
	AudioManager.play_bgm("ending")
	victory_overlay.visible = false
	dialog_panel.visible = false
	white_flash.color = Color(1, 1, 1, 1)

	eyelid_top.size = Vector2(1280, 360)
	eyelid_bottom.position = Vector2(0, 360)
	eyelid_bottom.size = Vector2(1280, 360)

	next_btn.pressed.connect(_advance)
	$VictoryOverlay/Center/Panel/VBox/PlayAgainBtn.pressed.connect(func():
		GameManager.start_new_game()
	)
	$VictoryOverlay/Center/Panel/VBox/MenuBtn.pressed.connect(func():
		GameManager.go_to_scene(GameManager.SCENE_MAIN_MENU)
	)

	_play_wake_sequence()


func _unhandled_input(event: InputEvent) -> void:
	if dialog_panel.visible and not _busy:
		if event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
			_advance()


func _play_wake_sequence() -> void:
	_busy = true
	# White flash from White Door fades out into dark closed eyes
	var tw := create_tween()
	tw.tween_property(white_flash, "color:a", 0.0, 1.1)
	await tw.finished

	# Blink 1: open partway -> close -> open fully (matching asset_bangun.mp4 wake-up rhythm)
	var b1 := create_tween()
	b1.set_parallel(true)
	b1.tween_property(eyelid_top, "size:y", 120.0, 0.7)
	b1.tween_property(eyelid_bottom, "position:y", 600.0, 0.7)
	b1.tween_property(eyelid_bottom, "size:y", 120.0, 0.7)
	await b1.finished

	var b2 := create_tween()
	b2.set_parallel(true)
	b2.tween_property(eyelid_top, "size:y", 360.0, 0.25)
	b2.tween_property(eyelid_bottom, "position:y", 360.0, 0.25)
	b2.tween_property(eyelid_bottom, "size:y", 360.0, 0.25)
	await b2.finished

	var b3 := create_tween()
	b3.set_parallel(true)
	b3.tween_property(eyelid_top, "size:y", 0.0, 0.95).set_trans(Tween.TRANS_SINE)
	b3.tween_property(eyelid_bottom, "position:y", 720.0, 0.95).set_trans(Tween.TRANS_SINE)
	b3.tween_property(eyelid_bottom, "size:y", 0.0, 0.95).set_trans(Tween.TRANS_SINE)
	await b3.finished

	dialog_panel.visible = true
	_busy = false
	_run_step(0)


func _advance() -> void:
	if _busy:
		return
	_step += 1
	_run_step(_step)


func _run_step(idx: int) -> void:
	var cname := GameManager.get_character_display_name()
	speaker_label.text = cname
	match idx:
		0:
			dialog_label.text = "Hah...?! Ini... kamarku? Lampu tidur... jendela kamar..."
		1:
			dialog_label.text = "Jadi hutan gelap, monster yang mengejarku, gua teka-teki, dan pintu putih cahaya tadi... semuanya hanyalah mimpi?!"
		2:
			dialog_label.text = "Syukurlah... Rasanya begitu nyata. Akhirnya aku benar-benar terbangun!"
			next_btn.text = "Selesai"
		_:
			dialog_panel.visible = false
			victory_overlay.visible = true
			stats_label.text = "Karakter: %s  |  Nyawa Tersisa: %d/%d  |  Skor Akhir: %d" % [
				cname, GameManager.lives, GameManager.max_lives, GameManager.score
			]
			AudioManager.play_sfx("victory")
