extends StaticBody2D

@export_enum("floating_island", "elevated_bridge", "stairs") var platform_type: String = "floating_island"
@export_enum("forest", "cave_harta", "cave_kolam") var theme: String = "forest"

const TEX_MAP := {
	"forest": {
		"floating_island": ["res://assets/obstacles/jalan1.png", Vector2(0.32, 0.32)],
		"elevated_bridge": ["res://assets/obstacles/jalan layang.png", Vector2(0.38, 0.38)],
		"stairs": ["res://assets/obstacles/tangga.png", Vector2(0.36, 0.36)],
	},
	"cave_harta": {
		"floating_island": ["res://assets/obstacles/gua_harta_pulau.png", Vector2(1.0, 1.0)],
		"elevated_bridge": ["res://assets/obstacles/gua_harta_jembatan.png", Vector2(1.0, 1.0)],
		"stairs": ["res://assets/obstacles/gua_harta_tangga.png", Vector2(1.0, 1.0)],
	},
	"cave_kolam": {
		"floating_island": ["res://assets/obstacles/gua_kolam_pulau.png", Vector2(1.0, 1.0)],
		"elevated_bridge": ["res://assets/obstacles/gua_kolam_jembatan.png", Vector2(1.0, 1.0)],
		"stairs": ["res://assets/obstacles/gua_kolam_tangga.png", Vector2(1.0, 1.0)],
	},
}

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_rebuild()


func set_theme_style(new_theme: String) -> void:
	theme = new_theme
	if is_node_ready():
		_rebuild()


func _rebuild() -> void:
	for c in get_children():
		if c is CollisionShape2D:
			c.queue_free()

	var theme_dict: Dictionary = TEX_MAP.get(theme, TEX_MAP["forest"])
	var entry: Array = theme_dict.get(platform_type, theme_dict["floating_island"])
	sprite.texture = load(entry[0])
	sprite.scale = entry[1]

	match platform_type:
		"floating_island":
			_add_box(Vector2(232, 26), Vector2(0, -34), true)
		"elevated_bridge":
			_add_box(Vector2(372, 24), Vector2(0, -18), true)
		"stairs":
			var step_w := 72.5
			var step_h := 37.4
			for i in range(5):
				var h := step_h * float(i + 1)
				var cx := -181.5 + step_w * (float(i) + 0.5)
				var cy := 93.5 - h * 0.5
				_add_box(Vector2(step_w, h), Vector2(cx, cy), false)


func _add_box(sz: Vector2, pos: Vector2, one_way: bool) -> void:
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = sz
	col.shape = rect
	col.position = pos
	col.one_way_collision = one_way
	add_child(col)
