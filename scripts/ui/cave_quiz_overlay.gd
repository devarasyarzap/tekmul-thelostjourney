extends CanvasLayer

signal quiz_completed(chosen_branch: String)

const QUESTIONS := [
	{
		"q": "Aku selalu menyala di tanganmu saat gelap dan mengusir bayangan hutan, tetapi bisa padam jika kehabisan minyak. Siapakah aku?",
		"options": ["Lentera", "Kompas", "Batu Berlumut", "Ranting Kering"],
		"correct": 0,
		"hint": "Lihat benda yang selalu dipegang karaktermu!"
	},
	{
		"q": "Untuk melewati monyet yang bergelantungan di sulur rendah tanpa terluka, gerakan apa yang harus kamu lakukan?",
		"options": ["Melompat tinggi", "Menunduk (S / Bawah)", "Diam di tempat", "Berjalan mundur"],
		"correct": 1,
		"hint": "Monyet tergantung di atas kepala!"
	},
	{
		"q": "Tiga ekor burung gagak bertengger di dahan gua. Satu terbang pergi lalu dua menyusul. Berapa gagak yang masih tersisa di dahan?",
		"options": ["2 ekor", "1 ekor", "0 ekor", "3 ekor"],
		"correct": 2,
		"hint": "1 + 2 = 3 gagak sudah terbang semua!"
	},
	{
		"q": "Jika kamu melihat batu besar atau semak berduri di depan jalur larimu, cara terbaik melewatinya adalah...",
		"options": ["Menunduk", "Melompat (Spasi / W)", "Menutup mata", "Berhenti"],
		"correct": 1,
		"hint": "Rintangan di tanah perlu dilangkahi dari atas!"
	},
	{
		"q": "Barang manakah yang bisa kamu kumpulkan di perjalanan untuk memulihkan nyawa yang berkurang?",
		"options": ["Semak Berduri", "Ramuan & Buah Ajaib", "Tunggul Pohon", "Burung Hantu"],
		"correct": 1,
		"hint": "Cari botol ramuan merah, buah emas, atau kristal hati!"
	},
	{
		"q": "Benda langit bercahaya yang menerangi hutan di malam hari dan memantul di langit gelap adalah...",
		"options": ["Pelangi", "Bulan", "Awan Hitam", "Kabut"],
		"correct": 1,
		"hint": "Ia bersinar bulat keemasan di langit malam!"
	},
]

var _current_q: Dictionary = {}

@onready var question_box: VBoxContainer = $Center/Panel/VBox/QuestionBox
@onready var door_choice_box: VBoxContainer = $Center/Panel/VBox/DoorChoiceBox
@onready var question_label: Label = $Center/Panel/VBox/QuestionBox/QuestionLabel
@onready var feedback_label: Label = $Center/Panel/VBox/QuestionBox/FeedbackLabel
@onready var option_buttons: Array[Button] = [
	$Center/Panel/VBox/QuestionBox/OptionsGrid/Opt0,
	$Center/Panel/VBox/QuestionBox/OptionsGrid/Opt1,
	$Center/Panel/VBox/QuestionBox/OptionsGrid/Opt2,
	$Center/Panel/VBox/QuestionBox/OptionsGrid/Opt3,
]


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(option_buttons.size()):
		var idx := i
		option_buttons[i].pressed.connect(func(): _on_answer_selected(idx))

	$Center/Panel/VBox/DoorChoiceBox/DoorsRow/DoorLeftBtn.pressed.connect(func():
		_choose_door("lorong_harta")
	)
	$Center/Panel/VBox/DoorChoiceBox/DoorsRow/DoorRightBtn.pressed.connect(func():
		_choose_door("kolam_bawah_tanah")
	)


func open_quiz() -> void:
	visible = true
	question_box.visible = true
	door_choice_box.visible = false
	feedback_label.text = ""

	_current_q = QUESTIONS[randi() % QUESTIONS.size()]
	question_label.text = _current_q["q"]
	var opts: Array = _current_q["options"]
	for i in range(option_buttons.size()):
		option_buttons[i].text = opts[i]
		option_buttons[i].disabled = false


func _on_answer_selected(idx: int) -> void:
	if idx == int(_current_q["correct"]):
		AudioManager.play_sfx("door_open")
		GameManager.add_score(100)
		feedback_label.modulate = Color(0.45, 1.0, 0.6)
		feedback_label.text = "Jawaban Benar! Segel Pintu Gua terbuka!"
		for b in option_buttons:
			b.disabled = true
		await get_tree().create_timer(0.8).timeout
		question_box.visible = false
		door_choice_box.visible = true
	else:
		AudioManager.play_sfx("wrong")
		feedback_label.modulate = Color(1.0, 0.45, 0.45)
		feedback_label.text = "Salah! (-1 Nyawa) Petunjuk: %s" % _current_q["hint"]
		option_buttons[idx].disabled = true
		GameManager.take_damage(1)
		if GameManager.is_game_over:
			visible = false


func _choose_door(branch: String) -> void:
	AudioManager.play_sfx("door_open")
	visible = false
	emit_signal("quiz_completed", branch)
