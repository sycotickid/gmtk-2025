extends StaticBody3D
class_name Computer

var MONITOR_ON: StandardMaterial3D = preload("res://assets/materials/monitor_on.tres")
var MONITOR_OFF: StandardMaterial3D = preload("res://assets/materials/monitor_off.tres")

@onready var screen:MeshInstance3D = $Monitor/Screen

@export var is_powered := true

func _ready():
	screen.set_surface_override_material(0, MONITOR_ON if is_powered else MONITOR_OFF)
