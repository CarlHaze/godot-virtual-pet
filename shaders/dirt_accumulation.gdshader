shader_type canvas_item;

// Dirt level parameter (0.0 = clean, 1.0 = very dirty)
uniform float dirt_level : hint_range(0.0, 1.0) = 0.0;

// Dirt color and opacity
uniform vec4 dirt_color : source_color = vec4(0.4, 0.3, 0.2, 0.8);

// Noise scale for dirt pattern
uniform float noise_scale : hint_range(0.1, 10.0) = 3.0;

// Dirt pattern intensity
uniform float dirt_intensity : hint_range(0.0, 3.0) = 2.0;

// Simple noise function
float random(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 uv) {
    vec2 i = floor(uv);
    vec2 f = fract(uv);

    float a = random(i);
    float b = random(i + vec2(1.0, 0.0));
    float c = random(i + vec2(0.0, 1.0));
    float d = random(i + vec2(1.0, 1.0));

    vec2 u = f * f * (3.0 - 2.0 * f);

    return mix(a, b, u.x) + (c - a) * u.y * (1.0 - u.x) + (d - b) * u.x * u.y;
}

void fragment() {
    // Get the original texture color
    vec4 original_color = texture(TEXTURE, UV);

    // If the pixel is transparent, keep it transparent
    if (original_color.a < 0.1) {
        COLOR = original_color;
    } else {
        // Generate noise pattern for dirt placement
        vec2 noise_uv = UV * noise_scale;
        float dirt_noise = noise(noise_uv);

        // Add some variation with multiple octaves of noise
        dirt_noise += noise(noise_uv * 2.0) * 0.5;
        dirt_noise += noise(noise_uv * 4.0) * 0.25;
        dirt_noise /= 1.75; // Normalize

        // Create dirt mask based on noise and dirt level
        // Make dirt appear more prominently at lower levels
        float dirt_threshold = 1.0 - (dirt_level * dirt_level * dirt_intensity);
        float dirt_mask = smoothstep(dirt_threshold, 1.0, dirt_noise);

        // Add base dirt coverage that increases with dirt level
        float base_dirt = dirt_level * 0.3;
        dirt_mask = max(dirt_mask, base_dirt * step(0.3, dirt_noise));

        // Apply dirt color over the original sprite with higher opacity
        float dirt_opacity = dirt_mask * dirt_color.a * (0.5 + dirt_level * 0.8);
        vec3 final_color = mix(original_color.rgb, dirt_color.rgb, dirt_opacity);

        // More pronounced darkening as pet gets dirtier
        float darkening = 1.0 - (dirt_level * 0.5);
        final_color *= darkening;

        COLOR = vec4(final_color, original_color.a);
    }
}