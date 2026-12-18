extends Control

@onready var cewe_btn: Button = $CenterBox/Panel/VBox/CharRow/CeweCard
@onready var cowo_btn: Button = $CenterBox/Panel/VBox/CharRow/CowoCard
@onready var char_info: Label = $CenterBox/Panel/VBox/CharInfo
@onready var start_btn: Button = $CenterBox/Panel/VBox/StartButton
@onready var guide_panel: Control = $GuideOverlay


func _ready() -> void:
	AudioManager.play_bgm("forest")
	guide_panel.visible = false
	_update_character_selection()

	cewe_btn.pressed.connect(func(): _select_char("cewe"))
	cowo_btn.pressed.connect(func(): _select_char("cowo"))
	start_btn.pressed.connect(func():
		AudioManager.play_sfx("door_open")
		GameManager.start_new_game()
	)
	$CenterBox/Panel/VBox/BtnRow/GuideButton.pressed.connect(func(): guide_panel.visible = true)
	$CenterBox/Panel/VBox/BtnRow/QuitButton.pressed.connect(func(): get_tree().quit())
	$GuideOverlay/Panel/VBox/CloseGuideBtn.pressed.connect(func(): guide_panel.visible = false)


func _select_char(kind: String) -> void:
	GameManager.chosen_character = kind
	AudioManager.play_sfx("collect")
	_update_character_selection()


func _update_character_selection() -> void:
	var is_cewe := GameManager.chosen_character == "cewe"
	cewe_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_cewe else Color(0.65, 0.65, 0.72, 0.85)
	cowo_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if not is_cewe else Color(0.65, 0.65, 0.72, 0.85)
	if is_cewe:
		char_info.text = "Karakter Terpilih: Lira (Pembawa Lentera)"
	else:
		char_info.text = "Karakter Terpilih: Raka (Penjelajah Hutan)"
