@tool
extends EditorPlugin

const PrototypeSprite3D = preload("res://addons/prototype_sprite_3d/prototype_sprite_3d.gd")
const MIN_GODOT_VERSION := "4.0"

func _enter_tree() -> void:
	# Check Godot version compatibility
	if not _is_compatible_version():
		push_error("Prototype Sprite 3D requires Godot %s or later. Current version: %s" % [MIN_GODOT_VERSION, Engine.get_version_info().string])
		return
	# Add the custom type to the editor
	var icon_path := "res://addons/prototype_sprite_3d/icon.svg"
	var icon: Texture2D = null
	if ResourceLoader.exists(icon_path):
		icon = load(icon_path) as Texture2D
	
	add_custom_type(
		"PrototypeSprite3D",
		"Sprite3D",
		PrototypeSprite3D,
		icon
	)
	print("Prototype Sprite 3D addon activated")

func _exit_tree() -> void:
	# Remove the custom type
	remove_custom_type("PrototypeSprite3D")
	print("Prototype Sprite 3D addon deactivated")

func _has_main_screen() -> bool:
	return false

func _get_plugin_name() -> String:
	return "Prototype Sprite 3D"

func _is_compatible_version() -> bool:
	var version_info := Engine.get_version_info()
	var major: int = version_info.major
	
	# Require Godot 4 or later
	return major >= 4