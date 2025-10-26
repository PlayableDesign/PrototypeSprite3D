@tool
class_name PrototypeSprite3D
extends Sprite3D
const CLASSNAME: String = "PrototypeSprite3D"

## A Sprite3D node for prototyping with placeholder textures and art pipeline integration.
##
## [b]Workflow:[/b]
## [br]1. [b]Generate:[/b] Create placeholder texture with desired world dimensions in meters
## [br]2. [b]Export:[/b] Export the placeholder as an art template at production resolution 
## [br]3. [b]Import:[/b] Import the final artwork which sets the correct pixel_size for world scale

# Data / State

#region Constants 

# Generation related constants
const PLACEHOLDER_COLOR: Color = Color.WHITE

# Grid related constants
const GRID_SHADER_PATH: String = "res://addons/prototype_sprite_3d/shaders/grid_shader_3d.shader"
const GRID_SHADER_UID: String = "uid://dkba01eicm4rv"
const PARAM_GRID_BACKGROUND_COLOR: String = "background_color"
const PARAM_GRID_LINE_WIDTH: String = "line_width"
const PARAM_GRID_ENABLE: String = "enable_grid"
const PARAM_UNLIT: String = "unlit"
const GRID_LINE_WIDTH_MAJOR: float = 0.03

# Export related constants
const EXPORT_LAYER: int = 19 # Layer 20 (0-based index) used for export rendering
const FILE_EXTENSION: String = ".png" # File extension used for exported images
const INVALID_CHARS := ['<', '>', ':', '"', '/', '\\', '|', '?', '*'] # Invalid filename characters

## Metadata key for the placeholder texture color setting
const META_COLOR: String = "prototype_color"
## Metadata key for the grid overlay enabled setting
const META_GRID_ENABLED: String = "prototype_grid_enabled"
## Metadata key for the sprite width in world meters
const META_WIDTH: String = "prototype_width_meters"
## Metadata key for the sprite height in world meters
const META_HEIGHT: String = "prototype_height_meters"
## Metadata key for the art directory path for exports
const META_EXTERNAL_ART_DIR: String = "prototype_external_art_directory"
## Metadata key for the art directory path for imports
const META_IMPORT_ART_DIR: String = "prototype_import_art_directory"
## Metadata key for the canvas configuration resource
const META_CANVAS: String = "prototype_canvas"

#endregion

#region Editor Exports

@export_group("Placeholder Texture")
## Base color for the generated placeholder texture.
##
## This solid color fills the entire placeholder texture before any grid overlay
## is applied. Choose colors that contrast well with your scene for better visibility
## during prototyping. 
@export var color: Color = Color.GRAY


## Enables or disables the grid overlay on the placeholder texture.
## 
## The grid overlay helps visualize the scale and dimensions of the sprite
## in the 3D scene. Enable this option to see a grid pattern on top of the
## placeholder texture; disable it for a solid color fill.
@export var enable_grid: bool = true

## Physical width of the sprite in world space meters.
##
## This determines how wide the sprite appears in your 3D scene. The generated
## texture resolution is calculated to maintain this exact world dimension.
## [br][b]Example scales:[/b]
## [br]• 0.5m: Small props, items
## [br]• 1-2m: Character sprites  
## [br]• 3-5m: Large objects, vehicles
## [br]• 10+m: Buildings, backgrounds
@export var width_meters: float = 1.0

## Physical height of the sprite in world space meters.
##
## This determines how tall the sprite appears in your 3D scene. Combined with
## width_meters, this defines the sprite's aspect ratio and scale. The texture
## resolution is calculated to maintain pixel density across both dimensions.
@export var height_meters: float = 1.0

## Canvas configuration defining the output resolution and properties for art templates.
##
## See the 'canvases' folder for pre-configured PrototypeCanvas resources.
@export var canvas: PrototypeCanvas

## Button to generate the placeholder texture based on current settings.
##
## Click to create a new placeholder texture with the specified dimensions,
## color, and grid overlay. 
@export_tool_button("Generate") var generate_button: Callable = _on_generate_pressed

@export_group("Export Template")

## Directory path where exported art templates will be saved.
##
## Choose a directory to export the art templates, which will then be imported
## into an art production pipeline and used to create final artwork.
@export_global_dir() var export_directory: String

## Button to export an art template based on current canvas and world dimensions.
##
## Generates and saves an image file in the specified export directory. 
@export_tool_button("Export") var export_button: Callable = _on_export_pressed

@export_group("Import Texture")
## Path to the final artwork file to replace the placeholder texture.
##
## The import process automatically loads this texture and applies the correct pixel_size 
## to maintain the world-space dimensions (width_meters × height_meters) specified.
@export_file("*.png", "*.jpg", "*.jpeg", "*.webp", "*.tga", "*.bmp", "*.gif") var import_file: String

## Button to import the final texture and replace the placeholder.
##
## After import, you can change the node type to a regular Sprite3D.
@export_tool_button("Import") var import_button: Callable = _on_import_pressed

#endregion

#region Member Variables

static var last_used_export_directory: String = ""

var _grid_shader_3d: Shader = null

#endregion

# Methods

#region Godot Lifecycle

## Initializes the node and restores persistent settings when loaded in the editor.
func _ready() -> void:
	if not Engine.is_editor_hint(): return
		
	# default to the last used export directory
	if not PrototypeSprite3D.last_used_export_directory.is_empty():
		export_directory = last_used_export_directory
	
	# restore the actual used parameters if they exists
	_restore_params()
	
	#load the default canvas if none is set
	if canvas == null:
		canvas = PrototypeCanvas.new()
		canvas.name = "Default Canvas"
	
	# update the editor
	notify_property_list_changed()
	
	# load the grid shader 
	_grid_shader_3d = load(GRID_SHADER_UID)
	if _grid_shader_3d == null:
		_grid_shader_3d = load(GRID_SHADER_PATH)
	
	assert(_grid_shader_3d != null, "%s: ERROR: Failed to load grid shader." % CLASSNAME)
	
## Saves the current parameters as node metadata.
func _save_params() -> void:
	set_meta(META_COLOR, color)
	set_meta(META_GRID_ENABLED, enable_grid)
	set_meta(META_WIDTH, width_meters)
	set_meta(META_HEIGHT, height_meters)
	set_meta(META_EXTERNAL_ART_DIR, export_directory)
	set_meta(META_IMPORT_ART_DIR, import_file)
	set_meta(META_CANVAS, canvas)

## Restores parameters from saved metadata.
func _restore_params() -> void:
	if has_meta(META_COLOR):
		color = get_meta(META_COLOR)
	if has_meta(META_GRID_ENABLED):
		enable_grid = get_meta(META_GRID_ENABLED)
	if has_meta(META_WIDTH):
		width_meters = get_meta(META_WIDTH)
	if has_meta(META_HEIGHT):
		height_meters = get_meta(META_HEIGHT)
	if has_meta(META_EXTERNAL_ART_DIR):
		export_directory = get_meta(META_EXTERNAL_ART_DIR)
		if export_directory.is_empty():
			export_directory = last_used_export_directory
	if has_meta(META_IMPORT_ART_DIR):
		import_file = get_meta(META_IMPORT_ART_DIR)
	if has_meta(META_CANVAS):
		canvas = get_meta(META_CANVAS)

#endregion


#region Tool Button Handlers

## Generates a new placeholder texture with accurate world-space scaling.
func _on_generate_pressed() -> void:
	if not Engine.is_editor_hint(): return

	assert(canvas != null, "%s: ERROR: an export canvas must be set before generating." % CLASSNAME)
	assert(width_meters > 0.0, "%s: ERROR: width_meters must be positive." % CLASSNAME)
	assert(height_meters > 0.0, "%s: ERROR: height_meters must be positive." % CLASSNAME)
	assert(_grid_shader_3d != null, "%s: ERROR: grid shader failed to load." % CLASSNAME)

	print("%s: INFO: generating new texture with dimensions: %s m x %s m " % [CLASSNAME, width_meters, height_meters])

	var size_meters: Vector2 = Vector2(width_meters, height_meters)
	
	# Generate base placeholder texture with exact pixel-per-meter scaling for perfect accuracy
	var placeholder_texture: ImageTexture = PrototypeTextureGenerator.generate_by_meters_exact(size_meters, PLACEHOLDER_COLOR)
	
	assert(placeholder_texture != null, "%s: ERROR: Failed to create a placeholder texture." % CLASSNAME)
	
	print("%s: generated placeholder texture" % CLASSNAME)

	self.texture = placeholder_texture
	self.pixel_size = _get_pixel_size(width_meters, height_meters, self.texture, self.scale)

	var grid_material := ShaderMaterial.new()
	grid_material.shader = _grid_shader_3d
	grid_material.set_shader_parameter(PARAM_GRID_ENABLE, enable_grid)
	grid_material.set_shader_parameter(PARAM_GRID_BACKGROUND_COLOR, color)
	grid_material.set_shader_parameter(PARAM_GRID_LINE_WIDTH, GRID_LINE_WIDTH_MAJOR)

	self.material_override = grid_material
	
	print("%s: set pixel_size: %s m per pixel" % [CLASSNAME, self.pixel_size])

	_save_params()
	notify_property_list_changed()
	print("%s: placeholder generation completed." % CLASSNAME)
	
## Exports a high-resolution art template for external art production pipeline.
func _on_export_pressed() -> void:
	if not Engine.is_editor_hint(): return

	assert(texture != null, "%s: ERROR: Cannot export template; texture is null." % CLASSNAME)
	assert(export_directory != null and export_directory.is_empty() == false, "%s: ERROR: export_directory must be set before exporting." % CLASSNAME)
	assert(width_meters > 0.0, "%s: ERROR: World dimensions must be greater than 0." % CLASSNAME)
	assert(height_meters > 0.0, "%s: ERROR: World dimensions must be greater than 0." % CLASSNAME)
	assert(canvas != null, "%s: ERROR: an export canvas must be set before exporting." % CLASSNAME)

	print("%s: exporting template to: %s with canvas size: %s pixels" % [CLASSNAME, export_directory, canvas.size])

	if export_directory != PrototypeSprite3D.last_used_export_directory:
		PrototypeSprite3D.last_used_export_directory = export_directory

	_save_params()

	await _export_image_async()

	print("%s: export process finished." % CLASSNAME)
	
	notify_property_list_changed()
	print("%s: export completed" % CLASSNAME)

## Imports final artwork and applies correct world-space scaling.
func _on_import_pressed() -> void:
	if not Engine.is_editor_hint(): return

	assert(import_file != null and import_file.is_empty() == false, "%s: ERROR: import_file must be set before importing." % CLASSNAME)
	assert(width_meters > 0.0, "%s: ERROR: World dimensions must be greater than 0." % CLASSNAME)
	assert(height_meters > 0.0, "%s: ERROR: World dimensions must be greater than 0." % CLASSNAME)

	var loaded_texture: Texture2D = ResourceLoader.load(import_file)

	assert(loaded_texture != null, "%s: ERROR: failed to load texture after import: %s" % [CLASSNAME, import_file])
	self.texture = loaded_texture
	self.material_override = null
	
	print("%s: texture assigned successfully: %s" % [CLASSNAME, import_file])

	self.pixel_size = _get_pixel_size(width_meters, height_meters, self.texture, self.scale)
	print("%s: set pixel_size: %s m per pixel" % [CLASSNAME, self.pixel_size])

	print("%s: import completed, you can change type to Sprite3D." % CLASSNAME)

#endregion

#region Private Helper Methods

## Calculates the pixel_size needed to achieve exact world dimensions.
func _get_pixel_size(p_width_meters: float, p_height_meters: float, p_texture: Texture2D, p_node_scale: Vector3) -> float:
	assert(p_texture != null, "%s: ERROR: Texture cannot be null in _get_pixel_size." % CLASSNAME)
	assert(p_node_scale.x != 0 and p_node_scale.y != 0, "%s: ERROR: Node scale components must be non-zero in _get_pixel_size." % CLASSNAME)
	assert(p_width_meters > 0, "%s: ERROR: p_width_meters must be positive in _get_pixel_size." % CLASSNAME)
	assert(p_height_meters > 0, "%s: ERROR: p_height_meters must be positive in _get_pixel_size." % CLASSNAME)

	var texture_size: Vector2 = p_texture.get_size()

	# Calculate the pixel_size required for each dimension independently
	# This accounts for texture resolution, world dimensions, and any node scaling
	var pixel_size_x: float = p_width_meters / (texture_size.x * p_node_scale.x)
	var pixel_size_y: float = p_height_meters / (texture_size.y * p_node_scale.y)

	# Use the smaller pixel_size to ensure both dimensions fit within specified bounds
	# This preserves aspect ratio while guaranteeing the sprite doesn't exceed world limits
	var calculated_pixel_size: float = min(pixel_size_x, pixel_size_y)

	return calculated_pixel_size


## Exports a Sprite3D node to an image file using a sub-viewport and orthographic camera.
func _export_image_async() -> void:
	#create a sub-viewport for offscreen rendering
	var viewport: Viewport = _export_add_subviewport()

	# add a copy of the prototype sprit to the viewport
	var sprite_copy: PrototypeSprite3D = _export_duplicate_sprite()
	viewport.add_child(sprite_copy)
	
	# add a camera to the viewport directly in front of the sprite
	var camera = _export_add_camera(sprite_copy.texture.get_size(), sprite_copy.pixel_size)
	viewport.add_child(camera)

	# Wait for one frame for the render to complete in the editor
	await RenderingServer.frame_post_draw
	
	# get image and save it to file
	var image: Image = viewport.get_texture().get_image()
	_export_save_file(image)
		
	# cleanup

	if camera != null:
		camera.queue_free()

	if sprite_copy != null:
		sprite_copy.queue_free()
	
	if viewport != null:
		viewport.queue_free()
	
## Adds a sub-viewport to the current edited scene for offscreen rendering.
func _export_add_subviewport() -> Viewport:
	var edited_scene_root = EditorInterface.get_edited_scene_root()
	assert(edited_scene_root != null, "%s: ERROR: Could not get the edited scene root from the EditorInterface.")

	# add a sub viewport to the editor scene tree
	var viewport: Viewport = SubViewport.new()
	viewport.size = canvas.size
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	edited_scene_root.add_child(viewport)
	
	return viewport

## Creates a duplicate of the current sprite configured for export rendering.
func _export_duplicate_sprite() -> Sprite3D:
	var sprite_copy = self.duplicate() as PrototypeSprite3D
	sprite_copy.name = "ExportSprite3D_Copy"
	sprite_copy.position = Vector3.ZERO
	sprite_copy.rotation = Vector3.ZERO
	sprite_copy.scale = Vector3.ONE
	sprite_copy.visible = true
	sprite_copy.layers = 1 << 19 # ensure this sprite is only on layer 20
	sprite_copy.material_override = self.material_override.duplicate() # ensure we have our own copy of the material
	sprite_copy.material_override.set_shader_parameter(PARAM_UNLIT, true) # remove lighting for export

	# create a texture for the export target size
	sprite_copy.texture = PrototypeTextureGenerator.generate_by_pixels(sprite_copy.canvas.size, sprite_copy.color)

	# recalculate pixel_size for the duplicated sprite 
	sprite_copy.pixel_size = _get_pixel_size(width_meters, height_meters, sprite_copy.texture, sprite_copy.scale)

	return sprite_copy

## Adds an orthographic camera to the viewport for rendering the sprite.
func _export_add_camera(p_texture_size: Vector2, p_pixel_size: float) -> Camera3D:
	var camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.cull_mask = 1 << EXPORT_LAYER # Only render layer where the sprite is located
	camera.near = 0.001
	camera.position = Vector3(0, 0, 0.001) # Slightly in front of the sprite
	camera.size = max(p_texture_size.x, p_texture_size.y) * p_pixel_size
	return camera

## Saves the rendered image to a file in the export directory.
func _export_save_file(p_image: Image) -> void:
	var sanitized_name: String = self.name.strip_edges()
	for invalid_char: String in INVALID_CHARS:
		sanitized_name = sanitized_name.replace(invalid_char, '_')

	var file_name = "%s%s%s" % [sanitized_name, self.canvas.suffix, FILE_EXTENSION]
	var file_path = export_directory.path_join(file_name)
	
	var err = p_image.save_png(file_path)

	if err != OK:
		push_error("%s: ERROR: failed to save image to '%s'. CODE: %s" % [CLASSNAME, file_path, err])
	else:
		print("%s: successfully exported image to '%s'" % [CLASSNAME, file_path])
		

#endregion
