extends Area2D

@export_enum("health_potion", "magic_berry", "heart_orb", "crystal_coin") var item_type: String = "health_potion"

const TEXTURES := {
	"health_potion": "res://assets/collectibles/health_potion.png",
	"magic_berry": "res://assets/collectibles/magic_berry.png",
	"heart_orb": "res://assets/collectibles/heart_orb.png",
	"crystal_coin": "res://assets/collectibles/crystal_coin.png",
}

var _origin_y: float
var _time: float = 0.0
var _collected: bool = false

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_origin_y = position.y
	sprite.texture = load(TEXTURES.get(item_type, TEXTURES["health_potion"]))
	sprite.scale = Vector2(0.75, 0.75)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _collected:
		return
	_time += delta
	position.y = _origin_y + sin(_time * 3.5) * 6.0


func _on_body_entered(body: Node2D) -> void:
	if _collected or not body.is_in_group("player"):
		return
	_collected = true
	set_deferred("monitoring", false)

	if item_type == "crystal_coin":
		GameManager.add_score(50)
	else:
		GameManager.heal_life(1)
		if body.has_method("on_heal_collected"):
			body.on_heal_collected()

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "position:y", position.y - 35.0, 0.28)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.28)
	tw.chain().tween_callback(queue_free)
