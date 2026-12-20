extends CharacterBody2D

@export var speed: float = 350.0
@export var jump_velocity: float = -635.0
@export var ground_accel: float = 2800.0
@export var air_accel: float = 1850.0
@export var ground_friction: float = 2900.0
@export var gravity_up: float = 1350.0
@export var gravity_down: float = 1900.0
@export var camera_limit_right: int = 3840

const COYOTE_TIME := 0.10
const JUMP_BUFFER_TIME := 0.12

var can_move: bool = true
var is_ducking: bool = false
var is_invincible: bool = false
var facing_right: bool = true

var _invincible_timer: float = 0.0
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _run_anim_timer: float = 0.0
var _run_frame_idx: int = 0
var _base_scale := Vector2(0.16, 0.16)
var _base_sprite_pos := Vector2(0.0, -4.0)
var _poses: Dictionary = {}

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	add_to_group("player")
	if GameManager:
		_poses = GameManager.get_character_poses()
		sprite.texture = _poses.get("idle")
	sprite.scale = _base_scale
	sprite.position = _base_sprite_pos
	sprite.rotation = 0.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_bottom = 720
	camera.limit_right = camera_limit_right
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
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

	var on_floor := is_on_floor()
	if on_floor:
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
		var g := gravity_up if velocity.y < 0.0 else gravity_down
		velocity.y = minf(velocity.y + g * delta, 980.0)

	if not can_move or GameManager.is_game_over:
		velocity.x = move_toward(velocity.x, 0.0, ground_friction * delta)
		move_and_slide()
		_update_visuals(delta)
		return

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	# Variable jump height like 2D Mario: releasing jump early cuts upward momentum
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.52

	var want_duck := Input.is_action_pressed("duck") and (on_floor or _coyote_timer > 0.0 or is_ducking)
	if want_duck != is_ducking:
		is_ducking = want_duck
		if is_ducking:
			_apply_ducking_shape()
			AudioManager.play_sfx("duck")
		else:
			_apply_standing_shape()

	var direction := Input.get_axis("move_left", "move_right")
	var target_speed := speed * (0.45 if is_ducking else 1.0)
	var accel := ground_accel if on_floor else air_accel

	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * target_speed, accel * delta)
		facing_right = direction > 0.0
	else:
		var fric := ground_friction if on_floor else air_accel * 0.45
		velocity.x = move_toward(velocity.x, 0.0, fric * delta)

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0 and not is_ducking:
		velocity.y = jump_velocity
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		AudioManager.play_sfx("jump")

	move_and_slide()
	position.x = clampf(position.x, 45.0, float(camera_limit_right - 45))

	# Smooth look-ahead camera offset so upcoming obstacles are clearly visible
	var desired_cam_x := 110.0 if facing_right else -70.0
	camera.offset.x = lerpf(camera.offset.x, desired_cam_x, minf(1.0, delta * 4.5))

	_update_visuals(delta)


func _apply_standing_shape() -> void:
	var cap := collision_shape.shape as CapsuleShape2D
	if cap:
		cap.radius = 25.0
		cap.height = 122.0
	collision_shape.position = Vector2(0.0, 0.0)


func _apply_ducking_shape() -> void:
	var cap := collision_shape.shape as CapsuleShape2D
	if cap:
		cap.radius = 22.0
		cap.height = 56.0
	collision_shape.position = Vector2(0.0, 33.0)


func _update_visuals(delta: float) -> void:
	sprite.flip_h = not facing_right
	sprite.scale = _base_scale
	sprite.position = _base_sprite_pos
	sprite.rotation = 0.0

	if not is_on_floor():
		sprite.texture = _poses.get("jump", sprite.texture)
		return

	if is_ducking:
		sprite.texture = _poses.get("duck", sprite.texture)
		return

	var horiz := absf(velocity.x)
	if horiz > 22.0:
		var step_interval := clampf(0.16 - (horiz / speed) * 0.06, 0.08, 0.16)
		_run_anim_timer += delta
		if _run_anim_timer >= step_interval:
			_run_anim_timer = 0.0
			_run_frame_idx = (_run_frame_idx + 1) % 4
		match _run_frame_idx:
			0:
				sprite.texture = _poses.get("run1", sprite.texture)
			1, 3:
				sprite.texture = _poses.get("idle", sprite.texture)
			2:
				sprite.texture = _poses.get("run2", sprite.texture)
	else:
		_run_anim_timer = 0.0
		_run_frame_idx = 0
		sprite.texture = _poses.get("idle", sprite.texture)


func take_hit(knockback_dir: float = -1.0) -> void:
	if is_invincible or GameManager.is_game_over:
		return
	if not GameManager.take_damage(1):
		return
	is_invincible = true
	_invincible_timer = 1.5
	velocity.y = -320.0
	velocity.x = knockback_dir * 220.0
	_flash_color(Color(1.0, 0.35, 0.35))


func on_heal_collected() -> void:
	_flash_color(Color(0.45, 1.0, 0.6))


func _flash_color(col: Color) -> void:
	sprite.modulate = col
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color(1, 1, 1, 1), 0.3)
