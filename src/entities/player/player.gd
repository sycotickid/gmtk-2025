extends CharacterBody3D
class_name Player

#region Inports
const FOOTSTEP_CARPET_000: AudioStreamOggVorbis = preload("res://assets/sfx/player/footstep_carpet_000.ogg")
const FOOTSTEP_CARPET_001: AudioStreamOggVorbis = preload("res://assets/sfx/player/footstep_carpet_001.ogg")
const FOOTSTEP_CARPET_002: AudioStreamOggVorbis = preload("res://assets/sfx/player/footstep_carpet_002.ogg")
const FOOTSTEP_CARPET_003: AudioStreamOggVorbis = preload("res://assets/sfx/player/footstep_carpet_003.ogg")
const FOOTSTEP_CARPET_004: AudioStreamOggVorbis = preload("res://assets/sfx/player/footstep_carpet_004.ogg")
const footsteps_carpet := [FOOTSTEP_CARPET_000, FOOTSTEP_CARPET_001, FOOTSTEP_CARPET_002, FOOTSTEP_CARPET_003, FOOTSTEP_CARPET_004]

const FLASHLIGHT_SWITCH_1 = preload("res://assets/sfx/player/flashlight_switch_1.ogg")
const FLASHLIGHT_SWITCH_2 = preload("res://assets/sfx/player/flashlight_switch_2.ogg")
const flashlight_switch := [FLASHLIGHT_SWITCH_1, FLASHLIGHT_SWITCH_2]
#endregion

@onready var collision = $Collision
@onready var camera: Camera3D = %Camera
@onready var flashlight = %Flashlight
@onready var footstep_player = %FootstepPlayer
@onready var flashlight_player = %FlashlightPlayer

@onready var fade_out: MeshInstance3D = $Camera/FadeOut

@export var move_speed := 5.0
@export var crawl_speed := 3.0
@export var jump_impulse := 8.0
@export var bob_curve: Curve
@export var coyote_frames := 6
@export var jump_buffer_frames := 6

var skip_flag := true

var midair_jumps = 0
var time_elapsed := 0.0

var jump_requested := false
var is_coyote_time := false
var was_on_floor_last_frame := true
var is_crouched := false
var coyote_time := coyote_frames
var buffer_time := 0

func _ready():
	GameManager.player = self
	flashlight.hide()
	
	var texture_alpha = (fade_out.get_surface_override_material(0) as StandardMaterial3D)
	var fade_out_tween = create_tween()
	fade_out_tween.tween_property(texture_alpha, "albedo_color", Color("black", 0.0), 3.0)
	await fade_out_tween.finished

func _physics_process(delta):
	print("coyote: ", coyote_time, ", buffer: ", buffer_time)
	var is_sprinting = GameManager.can_jump and Input.is_action_pressed("sprint")
	time_elapsed = fmod(time_elapsed + delta * (2 - float(is_crouched) + float(is_sprinting)), 1)
	if velocity.y < 0:
		velocity += get_gravity() * 2.5 * delta
	else:
		velocity += get_gravity() * 2.0 * delta
	
	#region Move
	var move_input := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := Vector3(move_input.x, 0.0, move_input.y).rotated(Vector3.UP, camera.rotation.y).normalized()
	
	var speed = crawl_speed if is_crouched else move_speed
	if is_sprinting:
		speed *= 1.5
	
	velocity.x = direction.x * (speed - (float(!is_on_floor()) * 1.5))
	velocity.z = direction.z * (speed - (float(!is_on_floor()) * 1.5))
	
	if Input.is_action_just_pressed("jump") and GameManager.can_jump and not is_crouched:
		jump_requested = true
		buffer_time = jump_buffer_frames
	
	if is_on_floor():
		if skip_flag:
			skip_flag = false
		if not was_on_floor_last_frame:
			coyote_time = coyote_frames
			was_on_floor_last_frame = true
			play_footstep()
		if GameManager.can_double_jump:
			midair_jumps = 1
		bob_camera(time_elapsed)
	else:
		if not skip_flag:
			coyote_time = maxi(0, coyote_time - 1)
			was_on_floor_last_frame = false
	
	if is_on_floor() or coyote_time > 0:
		if jump_requested and buffer_time > 0:
			velocity.y = jump_impulse
			jump_requested = false
	elif midair_jumps > 0 and jump_requested:
			velocity.y = jump_impulse * 1.25
			midair_jumps -= 1
			jump_requested = false
	
	move_and_slide()
	#endregion
	buffer_time = maxi(0, buffer_time - 1)
	if buffer_time <= 0:
		jump_requested = false

func _input(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera.rotation.y += deg_to_rad(-event.relative.x * 0.3)
		camera.rotation.x += deg_to_rad(-event.relative.y * 0.3)
		
		camera.rotation.x = clampf(camera.rotation.x, -1.6, 1.6)
	if GameManager.has_flashlight and event.is_action_pressed("flashlight"):
		play_flashlight_click()
		flashlight.visible = !flashlight.visible
	
	if is_on_floor() and GameManager.can_crouch:
		if event.is_action_pressed("crouch"):
			is_crouched = !is_crouched
		if event.is_action_released("crouch") and "toggle_crouch_setting" == "":
			is_crouched = false
		
		if is_crouched:
			var crouch_tween = create_tween()
			crouch_tween.tween_property(collision.shape, "height", 0.25, 0)
			crouch_tween.set_ease(Tween.EASE_OUT)
		else:
			var crouch_tween = create_tween()
			crouch_tween.tween_property(collision.shape, "height", 2, 0.25)
			crouch_tween.set_ease(Tween.EASE_IN)
			(collision.shape as CapsuleShape3D).radius = 0.5

func play_footstep():
	if not footstep_player.playing:
		footstep_player.stream = footsteps_carpet.get(randi() % footsteps_carpet.size())
		footstep_player.play(0)

func play_flashlight_click():
	flashlight_player.stop()
	flashlight_player.stream = flashlight_switch.get(randi() % flashlight_switch.size())
	flashlight_player.play(0)

func bob_camera(time: float):
	var velocity_ref := velocity
	velocity_ref.y = 0
	var ref_magnatude = velocity_ref.length()
	
	if abs(ref_magnatude) <= 0.0001:
		return
	
	var rotation_dampener = 0.5 if is_crouched else 0.1
	
	camera.rotation.z = clamp((camera.position.y - 1.55) * rotation_dampener, -0.5, 0.5)
	camera.position.y = lerpf(camera.position.y, bob_curve.sample(fmod(time, 1)), 1)
	
	if camera.position.y < 1.506:
		play_footstep()
