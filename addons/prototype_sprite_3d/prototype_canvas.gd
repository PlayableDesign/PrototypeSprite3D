@tool
class_name PrototypeCanvas
extends Resource

## A canvas resource that defines export template dimensions and properties.
##
## PrototypeCanvas is used to configure canvas sizes for exporting prototype textures
## with specific pixel dimensions, DPI settings, and calculated properties.

## DPI (Dots Per Inch) presets for different output quality levels.
enum DPI {
	LOW = 72, ## 72 DPI for web and screen graphics
	MEDIUM = 150, ## 150 DPI for high-quality display and basic print
	HIGH = 300 ## 300 DPI for professional printing
}

# Export Vars

@export_category("Canvas Settings")
## Canvas width in pixels. Range: 2-4096 pixels.
##
## [b]Power of Two Values:[/b]
## • 256, 512, 1024, 2048, 4096: Optimal for GPU textures
@export_range(2, 4096, 2) var pixel_width: int = 1024

## Canvas height in pixels. Range: 2-4096 pixels.
##
## [b]Power of Two Values:[/b]
## • 256, 512, 1024, 2048, 4096: Optimal for GPU textures
@export_range(2, 4096, 2) var pixel_height: int = 1024

## Resolution quality setting in dots per inch.
##
## [b]Recommended Usage:[/b]
## • LOW (72): Prototyping, screen preview, web graphics
## • MEDIUM (150): High-quality display, basic print
## • HIGH (300): Professional printing, final artwork
@export var dpi: DPI = DPI.LOW

@export_category("Canvas Properties")

## [color=gray][b]READ ONLY:[/b][/color] DPI value as integer for display purposes.
##
## [b]Examples:[/b] 72, 150, or 300 depending on selected DPI enum value.
@export var dpi_value: int:
	get:
		return dpi
		
## [color=gray][b]READ ONLY:[/b][/color] Simplified aspect ratio in standard format.
@export var aspect_ratio: String:
	get:
		var gcd_value: int = _calculate_gcd(pixel_width, pixel_height)
		var width_ratio: int = pixel_width / gcd_value
		var height_ratio: int = pixel_height / gcd_value
		return "%d:%d" % [width_ratio, height_ratio]

## [color=gray][b]READ ONLY:[/b][/color] Canvas orientation category based on aspect ratio.
##
## Automatically categorizes based on width-to-height ratio:
## [b]Examples:[/b]
## • Ratio > 1.5 → "Wide Landscape" (21:9, 32:9)
## • Ratio > 1.0 → "Landscape" (16:9, 16:10, 4:3)
## • Ratio = 1.0 → "Square" (1:1)
## • Ratio < 1.0 → "Portrait" (9:16, 3:4)
@export var orientation: String:
	get:
		var aspect_ratio: float = float(pixel_width) / float(pixel_height)
		if aspect_ratio > 1.5:
			return "Wide Landscape"
		elif aspect_ratio > 1.0:
			return "Landscape"
		elif aspect_ratio == 1.0:
			return "Square"
		else:
			return "Portrait"


# Public Properties

## File suffix for exported files based on canvas settings.
##
## Generates a descriptive suffix combining dimensions and DPI for file naming.
## [b]Examples:[/b]
## • 1920×1080 @ 72 DPI → "_1920x1080_72dpi"
## • 4096×2048 @ 300 DPI → "_4096x2048_300dpi"
var suffix: String:
	get:
		return "_%dx%d_%ddpi" % [pixel_width, pixel_height, dpi]

## Precise aspect ratio as floating point value.
##
## [b]Examples:[/b]
## • 1920×1080 → 1.777... (16:9)
## • 1920×1200 → 1.6 (16:10)
## • 1024×1024 → 1.0 (square)
var aspect_ratio_value: float:
	get:
		return float(pixel_width) / float(pixel_height)

## Larger of width or height dimensions.
##
## Useful for determining base resolution for aspect-ratio scaling.
## [b]Examples:[/b]
## • 1920×1080 → 1920
## • 1080×1920 → 1920
var max_resolution: int:
	get:
		return max(pixel_width, pixel_height)

## Smaller of width or height dimensions.
##
## Useful for memory optimization or minimum quality requirements.
## [b]Examples:[/b]
## • 1920×1080 → 1080
## • 4096×2048 → 2048
var min_resolution: int:
	get:
		return min(pixel_width, pixel_height)

## Canvas dimensions as Vector2i for direct use with Image/Texture functions.
##
## [b]Usage:[/b]
## [codeblock]
## var image = Image.create(canvas.size.x, canvas.size.y, false, Image.FORMAT_RGBA8)
## [/codeblock]
var size: Vector2i:
	get:
		return Vector2i(pixel_width, pixel_height)

# Helper Methods

## Calculates the Greatest Common Divisor using Euclidean algorithm.
##
## Used internally to reduce aspect ratios to their simplest form.
## [b]Examples:[/b]
## • _calculate_gcd(1920, 1080) → 120 → ratio becomes 16:9
## • _calculate_gcd(1024, 1024) → 1024 → ratio becomes 1:1
##
## [param a]: First integer value
## [param b]: Second integer value
## [return]: The largest positive integer that divides both a and b
func _calculate_gcd(a: int, b: int) -> int:
	while b != 0:
		var temp: int = b
		b = a % b
		a = temp
	return a
