extends Node3D

@onready var street: StreetController = $Street
@onready var wet_photo: WetPhoto = $WetPhoto


func _ready() -> void:
	wet_photo.interacted.connect(_on_wet_photo_interacted)


func _on_wet_photo_interacted() -> void:
	street.toggle_flood()
	wet_photo.set_memory_active(street.is_flooded())
