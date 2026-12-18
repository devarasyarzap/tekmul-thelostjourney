extends Area2D

signal portal_reached(portal_type: String)

@export_enum("cave_gate", "cave_exit", "white_door") var portal_type: String = "cave_gate"
@export var label_text: String = ""

var _triggered: bool = false
var _time: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var hint_label: Label = $HintLabel


func _ready() -> void:
	if portal_type == "white_door":
		sprite.texture = load("res://assets/ui/white_door.png")
		sprite.scale = Vector2(0.85, 0.85)
		hint_label.text = label_text if not label_text.is_empty() else "Pintu Putih Cahaya"
	else:
		sprite.texture = load("res://assets/ui/cave_door.png")
		sprite.scale = Vector2(0.85, 0.85)
		if not label_text.is_empty():
			hint_label.text = label_text
		elif portal_type == "cave_gate":
			hint_label.text = "Gerbang Gua"
		else:
			hint_label.text = "Jalan Keluar Gua"

	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_time += delta
	if portal_type == "white_door":
		var pulse := 1.0 + sin(_time * 3.0) * 0.04
		sprite.scale = Vector2(0.85 * pulse, 0.85 * pulse)
		sprite.modulate = Color(1.0, 1.0, 0.96 + 0.04 * sin(_time * 4.0), 1.0)


func reset_trigger() -> void:
	_triggered = false


func _on_body_entered(body: Node2D) -> void:
	if _triggered or not body.is_in_group("player"):
		return
	_triggered = true
	emit_signal("portal_reached", portal_type)
