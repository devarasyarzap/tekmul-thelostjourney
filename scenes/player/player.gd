extends CharacterBody2D

@export var speed: float = 310.0
@export var jump_velocity: float = -600.0
@export var acceleration: float = 2200.0
@export var friction: float = 2400.0
@export var custom_gravity: float = 1320.0
@export var camera_limit_right: int = 3840

var can_move: bool = true
var is_ducking: bool = false
var is_invincible: bool = false
var facing_right: bool = true

var _invincible_timer: float = 0.0
var _run_time: float = 0.0
var _base_scale := Vector2(0.16, 0.16)
var _base_sprite_pos := Vector2(0.0, -4.0)
var _stand_texture: Texture2D
var _duck_texture: Texture2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	add_to_group("player")
	if GameManager:
		_stand_texture = GameManager.get_character_texture()
		_duck_texture = GameManager.get_character_duck_texture()
		sprite.texture = _stand_texture
	sprite.scale = _base_scale
	sprite.position = _base_sprite_pos
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_bottom = 720
	camera.limit_right = camera_limit_right
	_apply_standing_shape()


func set_camera_limits(right_limit: int) -> void:
	camera_limit_right = right_limit
	if camera:
		camera.limit_right = right_limit


func _physics_process(delta: float) -> void:
	if _invincible_timer > 0.0:
		_invincible_timer -= delta
		sprite.modulate.a = 0.35 if int(_invincible_timer * 16.0) % 2 == 0 else 1.0
		if _invincible_timer <= 0.0:
			is_invincible = false
			sprite.modulate.a = 1.0

	if not is_on_floor():
		velocity.y += custom_gravity * delta

	if not can_move or GameManager.is_game_over:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		move_and_slide()
		_update_visuals(delta)
		return

	var want_duck := Input.is_action_pressed("duck") and is_on_floor()
	if want_duck != is_ducking:
		is_ducking = want_duck
		if is_ducking:
			_apply_ducking_shape()
			AudioManager.play_sfx("duck")
		else:
			_apply_standing_shape()

	var direction := Input.get_axis("move_left", "move_right")
	var current_speed := speed * (0.58 if is_ducking else 1.0)

	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * current_speed, acceleration * delta)
		facing_right = direction > 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_ducking:
		velocity.y = jump_velocity
		AudioManager.play_sfx("jump")

	move_and_slide()
	position.x = clampf(position.x, 45.0, float(camera_limit_right - 45))
	_update_visuals(delta)


func _apply_standing_shape() -> void:
	var cap := collision_shape.shape as CapsuleShape2D
	if cap:
		cap.radius = 26.0
		cap.height = 122.0
	collision_shape.position = Vector2(0.0, 0.0)


func _apply_ducking_shape() -> void:
	var cap := collision_shape.shape as CapsuleShape2D
	if cap:
		cap.radius = 22.0
		cap.height = 54.0
	collision_shape.position = Vector2(0.0, 34.0)


func _update_visuals(delta: float) -> void:
	sprite.flip_h = not facing_right
	# Keep sprite scale strictly uniform (no rubbery stretch/squash, crisp 2D Mario feel)
	sprite.scale = _base_scale
	sprite.rotation = 0.0

	if is_ducking:
		if _duck_texture:
			sprite.texture = _duck_texture
		sprite.position = _base_sprite_pos
	else:
		if _stand_texture:
			sprite.texture = _stand_texture
		if not is_on_floor():
			sprite.position = _base_sprite_pos
		elif absf(velocity.x) > 25.0:
			_run_time += delta * 15.0
			sprite.position = Vector2(_base_sprite_pos.x, _base_sprite_pos.y - absf(sin(_run_time)) * 4.5)
		else:
			_run_time = 0.0
			sprite.position = _base_sprite_pos


func take_hit(knockback_dir: float = -1.0) -> void:
	if is_invincible or GameManager.is_game_over:
		return
	if not GameManager.take_damage(1):
		return
	is_invincible = true
	_invincible_timer = 1.5
	velocity.y = -280.0
	velocity.x = knockback_dir * 210.0
	_flash_color(Color(1.0, 0.35, 0.35))


func on_heal_collected() -> void:
	_flash_color(Color(0.45, 1.0, 0.6))


func _flash_color(col: Color) -> void:
	sprite.modulate = col
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color(1, 1, 1, 1), 0.3)
