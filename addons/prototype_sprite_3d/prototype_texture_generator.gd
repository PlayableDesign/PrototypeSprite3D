class_name PrototypeTextureGenerator
extends RefCounted

## Static utility class for generating placeholder textures from world-space dimensions.

## Default resolution for placeholder textures (in pixels)
const PLACEHOLDER_RESOLUTION: int = 10

## Generates a placeholder texture from world-space meter dimensions.
static func generate_by_meters(p_size_meters, p_color: Color, p_resolution: int = PLACEHOLDER_RESOLUTION) -> ImageTexture:
	assert(p_size_meters.x > 0, "PrototypeTextureGenerator: p_size_meters.x must be positive in generate")
	assert(p_size_meters.y > 0, "PrototypeTextureGenerator: p_size_meters.y must be positive in generate")
	
	var size_pixels: Vector2i = _convert_meters_to_pixels(p_size_meters, p_resolution)

	return generate_by_pixels(size_pixels, p_color)


## Generates a placeholder texture from world-space meter dimensions using exact pixel-per-meter scaling.
## This method ensures perfect world-scale accuracy by using a fixed pixel-to-meter ratio.
## @param p_size_meters: World dimensions in meters
## @param p_color: Fill color for the texture
## @param p_pixels_per_meter: How many pixels represent 1 meter (e.g., 100 = 1cm per pixel)
## @return: ImageTexture with exact world-scale dimensions
static func generate_by_meters_exact(p_size_meters: Vector2, p_color: Color, p_pixels_per_meter: float = 100.0) -> ImageTexture:
	assert(p_size_meters.x > 0, "PrototypeTextureGenerator: p_size_meters.x must be positive")
	assert(p_size_meters.y > 0, "PrototypeTextureGenerator: p_size_meters.y must be positive")
	assert(p_pixels_per_meter > 0, "PrototypeTextureGenerator: p_pixels_per_meter must be positive")
	
	var size_pixels: Vector2i = _convert_meters_to_pixels_exact(p_size_meters, p_pixels_per_meter)
	
	return generate_by_pixels(size_pixels, p_color)


## Generates a placeholder texture from exact pixel dimensions.
static func generate_by_pixels(p_size_pixels: Vector2i, p_color: Color) -> ImageTexture:
	assert(p_size_pixels.x > 0, "PrototypeTextureGenerator: p_size_pixels.x must be positive in generate_by_pixels")
	assert(p_size_pixels.y > 0, "PrototypeTextureGenerator: p_size_pixels.y must be positive in generate_by_pixels")
	
	var new_image: Image = Image.create(p_size_pixels.x, p_size_pixels.y, false, Image.FORMAT_RGBA8)
	new_image.fill(p_color)

	var new_texture: ImageTexture = ImageTexture.new()
	new_texture.set_image(new_image)

	return new_texture


## Converts world-space meter dimensions to pixel dimensions with aspect ratio preservation.
static func _convert_meters_to_pixels(p_size_meters: Vector2, p_resolution: int) -> Vector2i:
	var result_size: Vector2i = Vector2i.ZERO
	
	var aspect_ratio: float = p_size_meters.x / p_size_meters.y

	if aspect_ratio >= 1.0:
		result_size.x = p_resolution
		# Use rounding instead of truncation to minimize precision loss
		result_size.y = max(1, int(round(p_resolution / aspect_ratio)))
	else:
		result_size.y = p_resolution
		# Use rounding instead of truncation to minimize precision loss
		result_size.x = max(1, int(round(p_resolution * aspect_ratio)))
	
	# Ensure minimum 1x1 texture size
	result_size.x = max(1, result_size.x)
	result_size.y = max(1, result_size.y)
	
	return result_size


## Converts world-space meter dimensions to exact pixel dimensions using fixed pixel-per-meter scaling.
## This method ensures perfect accuracy by directly multiplying meters by pixels-per-meter.
## @param p_size_meters: World dimensions in meters
## @param p_pixels_per_meter: How many pixels represent 1 meter (e.g., 100 = 1cm per pixel)
## @return: Exact pixel dimensions (minimum 1x1)
static func _convert_meters_to_pixels_exact(p_size_meters: Vector2, p_pixels_per_meter: float) -> Vector2i:
	var result_size: Vector2i = Vector2i()
	
	# Direct conversion: meters × pixels_per_meter = pixels
	result_size.x = max(1, int(round(p_size_meters.x * p_pixels_per_meter)))
	result_size.y = max(1, int(round(p_size_meters.y * p_pixels_per_meter)))
	
	return result_size
