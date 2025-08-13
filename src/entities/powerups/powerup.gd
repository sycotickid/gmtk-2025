extends Node3D

#region Imports
const SHOE_POWERUP: StandardMaterial3D = preload("res://src/entities/powerups/shoe_powerup.tres")
const KEY_POWERUP: StandardMaterial3D = preload("res://src/entities/powerups/key_powerup.tres")
const FLASHLIGHT_POWERUP: StandardMaterial3D = preload("res://src/entities/powerups/flashlight_powerup.tres")
const CROUCH_POWERUP = preload("res://src/entities/powerups/crouch_powerup.tres")

const BOOK_FLIP_1 = preload("res://assets/sfx/powerups/bookFlip1.ogg")
const BOOK_FLIP_2 = preload("res://assets/sfx/powerups/bookFlip2.ogg")
const BOOK_FLIP_3 = preload("res://assets/sfx/powerups/bookFlip3.ogg")
var book_flip := [BOOK_FLIP_1, BOOK_FLIP_2, BOOK_FLIP_3]
const CLOTH_1 = preload("res://assets/sfx/powerups/cloth1.ogg")
const CLOTH_2 = preload("res://assets/sfx/powerups/cloth2.ogg")
const CLOTH_3 = preload("res://assets/sfx/powerups/cloth3.ogg")
const CLOTH_4 = preload("res://assets/sfx/powerups/cloth4.ogg")
var cloth := [CLOTH_1, CLOTH_2, CLOTH_3, CLOTH_4]
const IMPACT_MINING_000 = preload("res://assets/sfx/powerups/impactMining_000.ogg")
const IMPACT_MINING_001 = preload("res://assets/sfx/powerups/impactMining_001.ogg")
const IMPACT_MINING_002 = preload("res://assets/sfx/powerups/impactMining_002.ogg")
const IMPACT_MINING_003 = preload("res://assets/sfx/powerups/impactMining_003.ogg")
const IMPACT_MINING_004 = preload("res://assets/sfx/powerups/impactMining_004.ogg")
var powerup_swoosh := [IMPACT_MINING_000, IMPACT_MINING_001, IMPACT_MINING_002, IMPACT_MINING_003, IMPACT_MINING_004]
#endregion

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var powerup_player = $MeshInstance3D/PowerupPlayer
@onready var powerup_swoosh_player = $MeshInstance3D/PowerupSwooshPlayer

@export_enum("Jump", "Key", "Flashlight", "DoubleJump", "Crouch") var power := 0
@export var bounce_curve: Curve

var time_elapsed := 0.0

var jump_dialogue = [
	"Hey! My tennis shoes!",
	"I can jump and sprint with these bad boys on!",
	"Now I don't have to worry about ruining my nice loafers",
	"Press [b]SPACE[/b] to jump and hold [b]SHIFT[/b] to sprint."
]

var key_dialogue = [
	"Aha. Security's master key card.",
	"I can get through locked doors with this!",
	"Too bad it won't work on the front door.",
	"Oh well, let's see what else I can find.",
	"You can now open all doors! (Except the front door)"
]

var flashlight_dialogue = [
	"Who would have thought the data guys would hold onto a flashlight of all things",
	"I guess they need help going through all of those filing cabinets...",
	"At least I can finally look around in those dark rooms.",
	"I wonder what I'll find next!",
	"Press [b]F[/b] to use the data team's flashlight!"
]

var crouch_dialogue = [
	"Woah! How did my joggers end up in the call center?",
	"I hope those interns didn't do anything weird with them...",
	"Oh well, with these, I am much more comfortable crawling around",
	"since I won't need to dirty my nice khaki's!",
	"As far as I know, the developer only put in one crawl space...",
	"That shouldn't be too hard to find... I think? (What did I just say?)",
	"Press [b]C[/b] to crouch around!"
]

var doublejump_dialogue = [
	"I wonder who lost their tennis shoes in this awesome crate fort...",
	"In any case, two pairs of shoes means a pair of jumps!",
	"It's just like ol' nan used to say: 'You can jump as many times as you have pairs of tennis shoes!'",
	"Press [b]SPACE[/b] while in the air to perform a double jump! (How realistic!)"
]

func _ready():
	match power:
		0: mesh.set_surface_override_material(0, SHOE_POWERUP)
		1: mesh.set_surface_override_material(0, KEY_POWERUP)
		2: mesh.set_surface_override_material(0, FLASHLIGHT_POWERUP)
		3: mesh.set_surface_override_material(0, SHOE_POWERUP)
		4: mesh.set_surface_override_material(0, CROUCH_POWERUP)

func _process(delta):
	time_elapsed = fmod(time_elapsed + delta * 0.5, 1)
	mesh.position.y = lerpf(mesh.position.y, bounce_curve.sample(time_elapsed), 1)

func _on_body_entered(body):
	if body is Player:
		#Play screen effect and/or particle effect
		match power:
			0: 
				GameManager.hud.begin_dialogue(jump_dialogue)
				GameManager.can_jump = true
			1: 
				GameManager.hud.begin_dialogue(key_dialogue)
				GameManager.has_key = true
			2: 
				GameManager.hud.begin_dialogue(flashlight_dialogue)
				GameManager.has_flashlight = true
			3: 
				GameManager.hud.begin_dialogue(doublejump_dialogue)
				GameManager.can_double_jump = true
			4: 
				GameManager.hud.begin_dialogue(crouch_dialogue)
				GameManager.can_crouch = true
		mesh.hide()
		play_sound()
		await powerup_swoosh_player.finished
		queue_free()

func play_sound():
	if power == 0 or power == 3 or power == 4:
		powerup_player.stream = cloth.get(randi() % cloth.size())
		powerup_player.play(0)
	elif power == 1 or power == 2:
		powerup_player.stream = book_flip.get(randi() % book_flip.size())
		powerup_player.play(0)
	powerup_swoosh_player.stream = powerup_swoosh.get(randi() % powerup_swoosh.size())
	powerup_swoosh_player.play(0)
