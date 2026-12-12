extends CharacterBody3D

@export_group("Gameplay")
@export var INVULNERABILITY_TIME: float = 3.0
@export_group("Movements")
@export_subgroup("Horizontal")
@export var MAX_SPEED: float = 40.0
@export var ACCELERATION: float = 120.0
@export var FRICTION: float = 1200.0
@export var WALL_JUMP_DIST: float = 40.0
@export_subgroup("Vertical")
@export var JUMP_FORCE: float = 40.0
@export var MIN_AIR_DISTANCE: float = 180.0
@export var GRAVITY: float = 120.0
@export var MAX_FALL_SPEED: float = 200.0
@export var MAX_WALL_FALL_SPEED: float = 48.0

@onready var left_wall_ray: RayCast3D = $LeftWallRay
@onready var right_wall_ray: RayCast3D = $RightWallRay

enum State {
	IDLE,
	RUN,
	RISE,
	FALL,
	WALL_SLIDE,
	DEAD
}
var state: State = State.IDLE

func get_horizontal_input() -> float:
	return Input.get_action_strength("player_right") - Input.get_action_strength("player_left")

func get_current_state(horizontal_input: float, wall_direction: int):
	if is_on_floor():
		if horizontal_input != 0:
			return State.RUN
		return State.IDLE
	else: 
		if velocity.y < 10:
			return State.RISE 
		else:
			if horizontal_input != 0 and horizontal_input == wall_direction:
				return State.WALL_SLIDE
			return State.FALL 

func vertical_movemnet(delta: float):
	velocity.y -= GRAVITY * delta

	if state == State.WALL_SLIDE:
		velocity.y = min(velocity.y, MAX_WALL_FALL_SPEED)
	else:
		velocity.y = min(velocity.y, MAX_FALL_SPEED) 

	if is_on_floor():
		if Input.is_action_just_pressed("player_up"):
			velocity.y += JUMP_FORCE
	else:
		if not Input.is_action_pressed("player_up") and velocity.y < -MIN_AIR_DISTANCE: 
			velocity.y = -MIN_AIR_DISTANCE
			

func horizontal_movement(delta: float, inputs: float): 
	if inputs == 0:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)
	else:
		velocity.x = move_toward(velocity.x, inputs * MAX_SPEED, ACCELERATION * delta)

func check_wall(raycast: RayCast3D):
	if raycast.is_colliding():
		return true
	return false

func get_wall_direction():
	var on_left_wall = int(check_wall(left_wall_ray))
	var on_right_wall = int(check_wall(right_wall_ray))
	return -on_left_wall + on_right_wall

func wall_jump_override(wall_direction: int):
	if wall_direction == 0 or is_on_floor():
		return
	if Input.is_action_just_pressed("player_up"):
		velocity.x = WALL_JUMP_DIST * -wall_direction
		velocity.y = JUMP_FORCE

func _physics_process(delta: float) -> void:
	var horizontal_input: float = get_horizontal_input() 
	var wall_direction: int = get_wall_direction()
	state = get_current_state(horizontal_input, wall_direction)
	vertical_movemnet(delta)
	horizontal_movement(delta, horizontal_input)
	wall_jump_override(wall_direction)
	move_and_slide()
	
func _ready() -> void:
	pass
