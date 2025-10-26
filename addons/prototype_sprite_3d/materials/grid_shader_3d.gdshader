
shader_type spatial;
render_mode blend_mix, cull_disabled;

// Prototype grid shader for Sprite3D placeholders.
//
// This shader draws a configurable major/minor grid onto the object surface
// using world-space coordinates. It is intended for editor preview and export
// templates so that grid spacing corresponds to real-world meters.

#define CENTER_OFFSET vec2(0.5, 0.5) // Offset to center the grid around object origin
#define METALLIC_DEFAULT 0.0
#define ROUGHNESS_DEFAULT 1.0

// Public uniforms (configured from GDScript):
// - line_width: visual thickness of major grid lines (in normalized 0..1 grid space)
// - enable_grid: toggle grid rendering on/off
// - grid_color / minor_grid_color / background_color: color controls
// - roughness_value: when lit, the PBR roughness for the background
// - unlit: when true the shader emits the grid color unlit (useful for exports)
// - pixels_per_meter: how many texture pixels represent 1 meter in world space.
//   Note: the shader currently assumes meter-based grid cells (major = 1m,
//   minor = 0.5m) and uses world_position coordinates directly. If you pass a
//   different pixels_per_meter from the material, the GDScript should ensure
//   this matches the exported texture resolution so the grid aligns visually.
uniform bool enable_grid = false;
uniform float line_width : hint_range(0.01, 0.1) = 0.03;
uniform vec4 major_grid_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 minor_grid_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 background_color : source_color = vec4(0.3, 0.3, 0.3, 1.0);
uniform bool unlit = false;

// Varyings carry world-space information from vertex -> fragment stage.
varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
    // Pass the vertex position and normal in object/local space so the
    // fragment stage can compute a world-aligned grid regardless of UVs.
    world_position = VERTEX;
    world_normal = NORMAL;
}

void fragment() {
    // Start with background color
    vec3 final_color = background_color.rgb;
    
    if (enable_grid) {
        // Determine the best 2D plane to project the world_position onto
        // based on the dominant component of the normal. This allows the
        // shader to draw a grid that aligns with the surface orientation
        // (floor vs wall vs face).
        vec3 abs_normal = abs(world_normal);
        vec2 grid_uv;
        
        if (abs_normal.y > 0.5) {
            // Horizontal surface (floor/ceiling) - use XZ space
            grid_uv = world_position.xz;
        } else if (abs_normal.x > 0.5) {
            // Vertical surface facing X direction - use YZ space
            grid_uv = world_position.yz;
        } else {
            // Vertical surface facing Z direction - use XY space
            grid_uv = world_position.xy;
        }
        
        // Optional centering offset: shift coordinates so grid lines fall
        // symmetrically around object origin. This makes the grid look
        // centered for objects that are placed at integer meter positions.
        grid_uv += vec2(CENTER_OFFSET);
        
        // Major grid: 1.0 meter spacing -> take fractional part of grid_uv
        vec2 major_grid_pos = fract(grid_uv);
        
        // Minor grid: 0.5 meter spacing -> double the frequency and fract
        vec2 minor_grid_uv = grid_uv * 2.0; // Double frequency for 0.5m intervals
        vec2 minor_grid_pos = fract(minor_grid_uv);
        
        // Create masks for major lines using the normalized 'line_width' value.
        // The 'step' function produces a hard-edged line; you can replace this
        // with smoothstep for anti-aliased soft lines if needed.
        float major_line_x = step(1.0 - line_width, major_grid_pos.x) + step(major_grid_pos.x, line_width);
        float major_line_y = step(1.0 - line_width, major_grid_pos.y) + step(major_grid_pos.y, line_width);
        float major_grid_line = clamp(major_line_x + major_line_y, 0.0, 1.0);
        
        // Minor lines are thinner; subtract major lines so they don't overlap
        float minor_line_width = line_width * 0.5;
        float minor_line_x = step(1.0 - minor_line_width, minor_grid_pos.x) + step(minor_grid_pos.x, minor_line_width);
        float minor_line_y = step(1.0 - minor_line_width, minor_grid_pos.y) + step(minor_grid_pos.y, minor_line_width);
        float minor_grid_line = clamp(minor_line_x + minor_line_y, 0.0, 1.0);
        minor_grid_line = minor_grid_line * (1.0 - major_grid_line);
        
        // Blend minor and major grid colors over the background
        final_color = mix(final_color, minor_grid_color.rgb, minor_grid_line);
        final_color = mix(final_color, major_grid_color.rgb, major_grid_line);
    }
    
    // Output: either unlit emission (good for template exports) or PBR
    if (unlit) {
        // Unlit: output color directly, ignore lighting
        ALBEDO = final_color;
        ROUGHNESS = ROUGHNESS_DEFAULT;
        METALLIC = METALLIC_DEFAULT;
        EMISSION = final_color;
    } else {
        // Lit: use normal PBR lighting
        ALBEDO = final_color;
        ROUGHNESS = ROUGHNESS_DEFAULT;
        METALLIC = METALLIC_DEFAULT;
    }
}