extends Area2D

@export_enum(
	"rock_big",
	"rock_double",
	"branch_leaf",
	"branch_dry",
	"hollow_log",
	"thorny_bush",
	"tree_stump",
	"monkey_hanging",
	"owl_flying",
	"crow_flying"
) var obstacle_type: String = "rock_big"

@export var patrol_range: float = 0.0
@export var move_speed: float = 100.0

const CONFIGS := {
	"rock_big": {
		"tex": "res://assets/obstacles/The Lost Journey - Aset Latar & Rintangan.png",
		"scale": Vector2(0.26, 0.26),
		"box": Vector2(64, 50),
		"hframes": 1,
		"aerial": false,
	},
	"rock_double": {
		"tex": "res://assets/obstacles/The Lost Journey - Aset Latar & Rintangan (1).png",
		"scale": Vector2(0.26, 0.26),
		"box": Vector2(66, 50),
		"hframes": 1,
		"aerial": false,
	},
	"branch_leaf": {
		"tex": "res://assets/obstacles/The Lost Journey - Aset Latar & Rintangan (2).png",
		"scale": Vector2(0.32, 0.32),
		"box": Vector2(88, 34),
		"hframes": 1,
		"aerial": false,
	},
	"branch_dry": {
		"tex": "res://assets/obstacles/The Lost Journey - Aset Latar & Rintangan (3).png",
		"scale": Vector2(0.28, 0.28),
		"box": Vector2(76, 40),
		"hframes": 1,
		"aerial": false,
	},
	"hollow_log": {
		"tex": "res://assets/obstacles/The Lost Journey - Aset Latar & Rintangan (4).png",
		"scale": Vector2(0.30, 0.30),
		"box": Vector2(84, 42),
		"hframes": 1,
		"aerial": false,
	},
	"thorny_bush": {
		"tex": "res://assets/obstacles/The Lost Journey - Aset Latar & Rintangan (5).png",
		"scale": Vector2(0.28, 0.28),
		"box": Vector2(74, 46),
		"hframes": 1,
		"aerial": false,
	},
	"tree_stump": {
		"tex": "res://assets/obstacles/The Lost Journey - Aset Latar & Rintangan (6).png",
		"scale": Vector2(0.28, 0.28),
		"box": Vector2(62, 48),
		"hframes": 1,
		"aerial": false,
	},
	"monkey_hanging": {
		"tex": "res://assets/obstacles/The Lost Journey - Aset Latar & Rintangan (7).png",
		"scale": Vector2(0.25, 0.25),
		"box": Vector2(54, 108),
		"hframes": 1,
		"aerial": true,
	},
	"owl_flying": {
		"tex": "res://assets/obstacles/The Lost Journey - Aset Latar & Rintangan (8).png",
		"scale": Vector2(0.21, 0.21),
		"box": Vector2(58, 44),
		"hframes": 1,
		"aerial": true,
	},
	"crow_flying": {
		"tex": "res://assets/obstacles/The Lost Journey - Aset Latar & Rintangan (9).png",
		"scale": Vector2(0.75, 0.75),
		"box": Vector2(56, 42),
		"hframes": 3,
		"aerial": true,
	},
}

var _origin: Vector2
var _time: float = 0.0
var _anim_timer: float = 0.0
var _dir: float = -1.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_origin = position
	_apply_config()
	body_entered.connect(_on_body_entered)


func _apply_config() -> void:
	var cfg: Dictionary = CONFIGS.get(obstacle_type, CONFIGS["rock_big"])
	sprite.texture = load(cfg["tex"])
	sprite.scale = cfg["scale"]
	sprite.hframes = cfg["hframes"]
	sprite.frame = 0

	var rect := RectangleShape2D.new()
	rect.size = cfg["box"]
	collision_shape.shape = rect
	collision_shape.position = Vector2.ZERO

	if obstacle_type == "monkey_hanging":
		collision_shape.position = Vector2(0, 10)


func _process(delta: float) -> void:
	_time += delta

	if obstacle_type == "monkey_hanging":
		rotation = sin(_time * 2.4) * 0.08
	elif obstacle_type == "owl_flying" or obstacle_type == "crow_flying":
		position.y = _origin.y + sin(_time * 3.8) * 8.0

	if patrol_range > 0.0:
		position.x += _dir * move_speed * delta
		if position.x <= _origin.x - patrol_range:
			position.x = _origin.x - patrol_range
			_dir = 1.0
		elif position.x >= _origin.x + patrol_range:
			position.x = _origin.x + patrol_range
			_dir = -1.0
		sprite.flip_h = _dir > 0.0

	if sprite.hframes > 1:
		_anim_timer += delta
		if _anim_timer >= 0.12:
			_anim_timer = 0.0
			sprite.frame = (sprite.frame + 1) % sprite.hframes


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_hit"):
		var knock := -1.0 if body.global_position.x <= global_position.x else 1.0
		body.take_hit(knock)
