extends Control

const START_FRAME := 48
const END_FRAME := 109
const VIDEO_FPS := 14.0

@onready var video_rect: TextureRect = $BedroomVideo
@onready var white_flash: ColorRect = $WhiteFlash
@onready var dialog_panel: PanelContainer = $DialogPanel
@onready var speaker_label: Label = $DialogPanel/Margin/VBox/Speaker
@onready var dialog_label: Label = $DialogPanel/Margin/VBox/DialogText
@onready var next_btn: Button = $DialogPanel/Margin/VBox/BottomRow/NextButton
@onready var victory_overlay: Control = $VictoryOverlay
@onready var stats_label: Label = $VictoryOverlay/Center/Panel/VBox/StatsLabel

var _frames: Array[Texture2D] = []
var _video_playing: bool = false
var _video_time: float = 0.0
var _step: int = 0


func _ready() -> void:
	AudioManager.play_bgm("ending")
	victory_overlay.visible = false
	dialog_panel.visible = false
	white_flash.color = Color(1, 1, 1, 1)

	for i in range(START_FRAME, END_FRAME + 1):
		var path := "res://assets/backgrounds/bangun_frames/frame_%03d.jpg" % i
		var tex := load(path) as Texture2D
		if tex:
			_frames.append(tex)

	if not _frames.is_empty():
		video_rect.texture = _frames[0]

	next_btn.pressed.connect(_advance)
	$VictoryOverlay/Center/Panel/VBox/PlayAgainBtn.pressed.connect(func():
		GameManager.start_new_game()
	)
	$VictoryOverlay/Center/Panel/VBox/MenuBtn.pressed.connect(func():
		GameManager.go_to_scene(GameManager.SCENE_MAIN_MENU)
	)

	_play_wake_video()


func _play_wake_video() -> void:
	_video_playing = false
	_video_time = 0.0
	var tw := create_tween()
	tw.tween_interval(1.2)
	tw.tween_callback(func(): _video_playing = true)
	tw.tween_property(white_flash, "color:a", 0.0, 1.4)


func _process(delta: float) -> void:
	if not _video_playing or _frames.is_empty():
		return
	_video_time += delta
	var idx := int(_video_time * VIDEO_FPS)
	if idx >= _frames.size():
		_video_playing = false
		video_rect.texture = _frames[_frames.size() - 1]
		dialog_panel.visible = true
		_run_step(0)
	else:
		video_rect.texture = _frames[idx]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		if _video_playing and _video_time > 0.6:
			_video_playing = false
			if not _frames.is_empty():
				video_rect.texture = _frames[_frames.size() - 1]
			white_flash.color.a = 0.0
			dialog_panel.visible = true
			_run_step(0)
		elif dialog_panel.visible:
			_advance()


func _advance() -> void:
	_step += 1
	_run_step(_step)


func _run_step(idx: int) -> void:
	var cname := GameManager.get_character_display_name()
	speaker_label.text = cname
	match idx:
		0:
			dialog_label.text = "Hah...?! Ini... kamarku? Lampu tidur... selimutku..."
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
