extends CharacterBody2D

# === CONSTANTES ===
const SPEED = 200
const AIR_FRICTION = 0.05
const GROUND_FRICTION = 0.2
const JUMP_FORCE = -400
const WALL_JUMP_FORCE = Vector2(300, -400)
const DASH_SPEED = 600
const DASH_TIME = 0.2
const GRAVITY = 900

# === VARIABLES ===
var wall_direction = 0
var is_dashing = false
var dash_timer = 0.0
var dash_available_in_air = true

func _physics_process(delta):
	# === DASH ACTIVO ===
	if is_dashing:
		dash_timer -= delta
		if dash_timer <= 0:
			is_dashing = false
			velocity = Vector2.ZERO # detener completamente al terminar el dash
		move_and_slide()
		return

	# === GRAVEDAD ===
	velocity.y += GRAVITY * delta

	# === MOVIMIENTO HORIZONTAL ===
	var input_direction = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	var friction = GROUND_FRICTION if is_on_floor() else AIR_FRICTION
	velocity.x = lerp(velocity.x, input_direction * SPEED, friction)

	# === DASH ===
	if Input.is_action_just_pressed("dash"):
		if is_on_floor():
			# Dash libre en el suelo
			start_dash()
		elif dash_available_in_air:
			# Dash único en el aire
			start_dash()
			dash_available_in_air = false

	# === SALTO NORMAL ===
	if is_on_floor() and Input.is_action_just_pressed("ui_accept"):
		velocity.y = JUMP_FORCE
		dash_available_in_air = true # recargar dash al saltar

	# === WALL JUMP ===
	if is_on_wall_only() and Input.is_action_just_pressed("ui_accept"):
		wall_direction = get_wall_direction()
		velocity = Vector2(-wall_direction * WALL_JUMP_FORCE.x, WALL_JUMP_FORCE.y)
		dash_available_in_air = true # recargar dash al hacer wall jump

	move_and_slide()

func start_dash():
	is_dashing = true
	dash_timer = DASH_TIME
	var dash_dir = Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	).normalized()
	if dash_dir == Vector2.ZERO:
		dash_dir = Vector2(1, 0) # Dash hacia la derecha por defecto
	velocity = dash_dir * DASH_SPEED

func get_wall_direction() -> int:
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var normal = collision.get_normal()
		if normal.x > 0.9:
			return -1 # pared a la derecha
		elif normal.x < -0.9:
			return 1 # pared a la izquierda
	return 0
