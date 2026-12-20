extends Control

@onready var bg: TextureRect = $Background
@onready var player_sprite: Sprite2D = $Actors/PlayerSprite
@onready var monster_sprite: Sprite2D = $Actors/MonsterSprite
@onready var alert_label: Label = $Actors/AlertLabel
@onready var eyelid_top: ColorRect = $EyelidTop
@onready var eyelid_bottom: ColorRect = $EyelidBottom
@onready var speaker_label: Label = $DialogPanel/Margin/VBox/Speaker
@onready var dialog_label: Label = $DialogPanel/Margin/VBox/DialogText
@onready var next_btn: Button = $DialogPanel/Margin/VBox/BottomRow/NextButton
@onready var skip_btn: Button = $DialogPanel/Margin/VBox/BottomRow/SkipButton
@onready var fade_rect: ColorRect = $FadeRect

var _step: int = 0
var _busy: bool = false
var _shake_time: float = 0.0
var _base_bg_pos: Vector2


func _ready() -> void:
	AudioManager.play_bgm("forest")
	_base_bg_pos = bg.position
	player_sprite.texture = GameManager.get_character_texture()
	player_sprite.position = Vector2(460, 520)
	player_sprite.rotation = -1.35
	monster_sprite.visible = false
	monster_sprite.position = Vector2(1420, 440)
	alert_label.visible = false
	fade_rect.color = Color(0, 0, 0, 0)

	eyelid_top.size = Vector2(1280, 360)
	eyelid_bottom.position = Vector2(0, 360)
	eyelid_bottom.size = Vector2(1280, 360)

	next_btn.pressed.connect(_advance)
	skip_btn.pressed.connect(_start_game)
	_run_step(0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		_advance()
	elif event.is_action_pressed("ui_cancel"):
		_start_game()


func _process(delta: float) -> void:
	if _shake_time > 0.0:
		_shake_time -= delta
		bg.position = _base_bg_pos + Vector2(randf_range(-10.0, 10.0), randf_range(-7.0, 7.0))
	else:
		bg.position = _base_bg_pos


func _advance() -> void:
	if _busy:
		return
	_step += 1
	_run_step(_step)


func _run_step(idx: int) -> void:
	var cname := GameManager.get_character_display_name()
	match idx:
		0:
			_busy = true
			speaker_label.text = cname
			dialog_label.text = "Ugh... kepalaku terasa berat... Di mana aku sekarang?"
			var tw := create_tween()
			tw.set_parallel(true)
			tw.tween_property(eyelid_top, "size:y", 0.0, 1.4).set_trans(Tween.TRANS_SINE)
			tw.tween_property(eyelid_bottom, "position:y", 720.0, 1.4).set_trans(Tween.TRANS_SINE)
			tw.tween_property(eyelid_bottom, "size:y", 0.0, 1.4).set_trans(Tween.TRANS_SINE)
			await tw.finished
			_busy = false
		1:
			_busy = true
			speaker_label.text = cname
			dialog_label.text = "Aku terbangun dari pingsan di tengah hutan berkabut... Bagaimana aku bisa sampai di sini?"
			var poses := GameManager.get_character_poses()
			player_sprite.texture = poses.get("idle", player_sprite.texture)
			var tw := create_tween()
			tw.tween_property(player_sprite, "rotation", 0.0, 0.55).set_trans(Tween.TRANS_BACK)
			await tw.finished
			_busy = false
		2:
			_busy = true
			AudioManager.play_sfx("roar")
			_shake_time = 1.0
			alert_label.visible = true
			alert_label.position = player_sprite.position + Vector2(-18, -110)
			speaker_label.text = "Suara Misterius (Dari Belakang)"
			dialog_label.text = "GRRROOOAAARRR!! *Auman keras menggema di balik pepohonan*"
			await get_tree().create_timer(0.9).timeout
			_busy = false
		3:
			_busy = true
			alert_label.visible = false
			speaker_label.text = cname
			dialog_label.text = "Suara monster dari belakang?! Aku harus lari secepatnya!"
			var poses := GameManager.get_character_poses()
			player_sprite.texture = poses.get("run1", player_sprite.texture)
			var tw := create_tween()
			tw.tween_property(player_sprite, "position:x", 650.0, 0.65).set_trans(Tween.TRANS_QUAD)
			await tw.finished
			_busy = false
		4:
			_busy = true
			AudioManager.play_sfx("roar")
			_shake_time = 0.8
			monster_sprite.visible = true
			monster_sprite.flip_h = true
			var tw := create_tween()
			tw.set_parallel(true)
			tw.tween_property(monster_sprite, "position:x", 920.0, 0.65).set_trans(Tween.TRANS_EXPO)
			tw.tween_property(player_sprite, "position:x", 360.0, 0.35).set_delay(0.25)
			speaker_label.text = cname
			dialog_label.text = "TIDAK!! Aku malah berhadapan langsung dengan monster itu! Aku harus terus berlari melewati semua rintangan!"
			next_btn.text = "Mulai Berlari!"
			await tw.finished
			_busy = false
		_:
			_start_game()


func _start_game() -> void:
	if _busy:
		return
	_busy = true
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 1.0, 0.45)
	await tw.finished
	GameManager.go_to_scene(GameManager.SCENE_FOREST_1)
