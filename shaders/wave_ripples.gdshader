shader_type canvas_item;

uniform float wave_speed : hint_range(0.01, 0.5) = 0.1;
uniform float wave_amplitude : hint_range(0.0, 0.05) = 0.01;
uniform float wave_frequency : hint_range(1.0, 10.0) = 3.0;
uniform float ripple_count : hint_range(2.0, 8.0) = 4.0;
uniform vec4 base_color : source_color = vec4(0.0, 0.42, 0.58, 1.0);

void fragment() {
    vec2 uv = UV;

    // Create multiple wave layers moving top to bottom
    float time_offset = TIME * wave_speed;

    // Primary wave - moves top to bottom
    float wave1 = sin((uv.y - time_offset) * wave_frequency * PI * 2.0) * wave_amplitude;

    // Secondary wave with different frequency - also top to bottom
    float wave2 = sin((uv.y - time_offset * 0.8) * wave_frequency * 1.5 * PI * 2.0) * wave_amplitude * 0.7;

    // Horizontal ripples that fade towards edges
    float horizontal_fade = 1.0 - abs(uv.x - 0.5) * 2.0;
    horizontal_fade = smoothstep(0.0, 1.0, horizontal_fade);

    // Combine waves
    float combined_wave = (wave1 + wave2) * horizontal_fade;

    // Apply subtle displacement to create ripple effect
    vec2 displaced_uv = uv + vec2(combined_wave, 0.0);

    // Create color variation based on wave displacement
    float wave_intensity = abs(combined_wave) * 20.0;
    vec3 wave_color = base_color.rgb + vec3(wave_intensity * 0.1);

    COLOR = vec4(wave_color, base_color.a);
}