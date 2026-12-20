extends Area2D

@export_enum(
	"batu",
	"tumpukan_batu",
	"batu_runcing",
	"batu_menggelinding",
	"akar",
	"batang_kayu",
	"ranting_kering",
	"ranting_pohon",
	"semak",
	"monyet",
	"ranting_gelantung",
	"burung",
	"gagak",
	"kelelawar",
	"lebah",
	"nyamuk",
	"stalaktit_harta",
	"stalaktit_kolam"
) var obstacle_type: String = "batu"

@export var patrol_range: float = 0.0
@export var move_speed: float = 110.0

const CONFIGS := {
	"batu": {
		"tex": "res://assets/obstacles/batu.png",
		"scale": Vector2(0.25, 0.25),
		"box": Vector2(46, 50),
		"hframes": 1,
	},
	"tumpukan_batu": {
		"tex": "res://assets/obstacles/tumpukan batu.png",
		"scale": Vector2(0.28, 0.28),
		"box": Vector2(60, 56),
		"hframes": 1,
	},
	"batu_runcing": {
		"tex": "res://assets/obstacles/batu runcing.png",
		"scale": Vector2(0.19, 0.19),
		"box": Vector2(40, 72),
		"hframes": 1,
	},
	"batu_menggelinding": {
		"tex": "res://assets/obstacles/batu menggelinding.png",
		"scale": Vector2(0.14, 0.14),
		"box": Vector2(52, 52),
		"hframes": 1,
	},
	"akar": {
		"tex": "res://assets/obstacles/akar.png",
		"scale": Vector2(0.27, 0.27),
		"box": Vector2(52, 52),
		"hframes": 1,
	},
	"batang_kayu": {
		"tex": "res://assets/obstacles/batang kayu.png",
		"scale": Vector2(0.28, 0.28),
		"box": Vector2(80, 40),
		"hframes": 1,
	},
	"ranting_kering": {
		"tex": "res://assets/obstacles/ranting kering.png",
		"scale": Vector2(0.28, 0.28),
		"box": Vector2(34, 54),
		"hframes": 1,
	},
	"ranting_pohon": {
		"tex": "res://assets/obstacles/ranting pohon.png",
		"scale": Vector2(0.28, 0.28),
		"box": Vector2(80, 42),
		"hframes": 1,
	},
	"semak": {
		"tex": "res://assets/obstacles/semak.png",
		"scale": Vector2(0.26, 0.26),
		"box": Vector2(48, 52),
		"hframes": 1,
	},
	"monyet": {
		"tex": "res://assets/obstacles/monyet.png",
		"scale": Vector2(0.23, 0.23),
		"box": Vector2(48, 100),
		"hframes": 1,
	},
	"ranting_gelantung": {
		"tex": "res://assets/obstacles/ranting gelantung.png",
		"scale": Vector2(0.34, 0.34),
		"box": Vector2(146, 54),
		"hframes": 1,
	},
	"burung": {
		"tex": "res://assets/obstacles/burung.png",
		"scale": Vector2(0.21, 0.21),
		"box": Vector2(54, 48),
		"hframes": 1,
	},
	"gagak": {
		"tex": "res://assets/obstacles/gagak.png",
		"scale": Vector2(0.30, 0.30),
		"box": Vector2(54, 52),
		"hframes": 3,
	},
	"kelelawar": {
		"tex": "res://assets/obstacles/kelelawar.png",
		"scale": Vector2(0.13, 0.13),
		"box": Vector2(70, 44),
		"hframes": 1,
	},
	"lebah": {
		"tex": "res://assets/obstacles/lebah.png",
		"scale": Vector2(0.13, 0.13),
		"box": Vector2(54, 52),
		"hframes": 1,
	},
	"nyamuk": {
		"tex": "res://assets/obstacles/nyamuk.png",
		"scale": Vector2(0.15, 0.15),
		"box": Vector2(48, 50),
		"hframes": 1,
	},
	"stalaktit_harta": {
		"tex": "res://assets/obstacles/stalaktit_harta.png",
		"scale": Vector2(1.0, 1.0),
		"box": Vector2(146, 54),
		"hframes": 1,
	},
	"stalaktit_kolam": {
		"tex": "res://assets/obstacles/stalaktit_kolam.png",
		"scale": Vector2(1.0, 1.0),
		"box": Vector2(146, 54),
		"hframes": 1,
	},
}

const FLYERS := ["burung", "gagak", "kelelawar", "lebah", "nyamuk"]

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


func set_obstacle_type(new_type: String) -> void:
	obstacle_type = new_type
	if is_node_ready():
		_apply_config()


func _apply_config() -> void:
	var cfg: Dictionary = CONFIGS.get(obstacle_type, CONFIGS["batu"])
	sprite.texture = load(cfg["tex"])
	sprite.scale = cfg["scale"]
	sprite.hframes = cfg["hframes"]
	sprite.frame = 0

	var rect := RectangleShape2D.new()
	rect.size = cfg["box"]
	collision_shape.shape = rect
	collision_shape.position = Vector2.ZERO

	if obstacle_type == "monyet":
		collision_shape.position = Vector2(0, 12)
	elif obstacle_type in ["ranting_gelantung", "stalaktit_harta", "stalaktit_kolam"]:
		collision_shape.position = Vector2(0, 6)
	elif obstacle_type in FLYERS:
		collision_shape.position = Vector2(0, 6)


func _process(delta: float) -> void:
	_time += delta

	if obstacle_type == "monyet":
		rotation = sin(_time * 2.4) * 0.08
	elif obstacle_type == "batu_menggelinding":
		sprite.rotation += _dir * delta * 5.2
	elif obstacle_type in FLYERS:
		position.y = _origin.y + sin(_time * 3.8) * 5.0

	if patrol_range > 0.0:
		position.x += _dir * move_speed * delta
		if position.x <= _origin.x - patrol_range:
			position.x = _origin.x - patrol_range
			_dir = 1.0
		elif position.x >= _origin.x + patrol_range:
			position.x = _origin.x + patrol_range
			_dir = -1.0
		if obstacle_type != "batu_menggelinding":
			sprite.flip_h = _dir < 0.0 if obstacle_type in ["gagak", "lebah", "nyamuk"] else _dir > 0.0

	if sprite.hframes > 1:
		_anim_timer += delta
		if _anim_timer >= 0.12:
			_anim_timer = 0.0
			sprite.frame = (sprite.frame + 1) % sprite.hframes


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_hit"):
		var knock := -1.0 if body.global_position.x <= global_position.x else 1.0
		body.take_hit(knock)
