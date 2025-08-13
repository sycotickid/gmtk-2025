extends Node3D

@onready var folder_1 = $folder
@onready var folder_2 = $folder2
@onready var folder_3 = $folder3
@onready var folder_4 = $folder4
@onready var folder_5 = $folder5

@export_range(0, 5) var folders_on_rack: int

func _ready():
	var folders := [folder_1, folder_2, folder_3, folder_4, folder_5]
	for f in folders_on_rack:
		(folders.get(f) as Node3D).show()
