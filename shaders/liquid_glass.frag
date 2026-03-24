#include <flutter/runtime_effect.glsl>

uniform vec2  u_resolution;
uniform vec2  u_glass_center;
uniform vec2  u_glass_size;
uniform float u_corner_radius;
uniform float u_blur_intensity;
uniform float u_distortion;
uniform float u_aberration;
uniform float u_tint;
uniform float u_edge_glow;
uniform sampler2D u_texture;

out vec4 frag_color;

// ── Rounded-rect SDF ──────────────────────────────────────────────────────────
// Returns: negative inside, 0 on border, positive outside
float sdf_rounded_rect(vec2 p, vec2 half_size, float r) {
    vec2 d = abs(p) - half_size + vec2(r);
    return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)) - r;
}

// ── Sample background at pixel coords ─────────────────────────────────────────
vec3 sample_bg(vec2 pixel) {
    vec2 uv = clamp(pixel / u_resolution, 0.001, 0.999);
    return texture(u_texture, uv).rgb;
}

// ── 5×5 Gaussian blur ─────────────────────────────────────────────────────────
vec3 blur_sample(vec2 coord, float radius) {
    vec3 color = vec3(0.0);
    float total = 0.0;
    for (int x = -2; x <= 2; x++) {
        for (int y = -2; y <= 2; y++) {
            float w = exp(-0.5 * float(x*x + y*y) / 2.25);
            color += sample_bg(coord + vec2(float(x), float(y)) * radius) * w;
            total += w;
        }
    }
    return color / total;
}

// ── Thin bright rim just inside the glass border ──────────────────────────────
float edge_highlight(float inv_sdf, float width) {
    return smoothstep(0.0, width, inv_sdf) * smoothstep(width * 2.5, width, inv_sdf);
}

// ── Fresnel-like specular (grazing-angle reflection) ──────────────────────────
float fresnel_spec(vec2 norm_coord, vec2 light_dir) {
    return pow(1.0 - abs(dot(normalize(norm_coord), light_dir)), 3.0);
}

void main() {
    vec2 frag_coord = FlutterFragCoord().xy;
    vec2 glass_coord = frag_coord - u_glass_center;

    // SDF — classify pixel
    float raw_sdf  = sdf_rounded_rect(glass_coord, u_glass_size, u_corner_radius);
    float inv_sdf  = -raw_sdf / min(u_glass_size.x, u_glass_size.y);

    // Outside → plain background
    if (inv_sdf < 0.0) {
        frag_color = vec4(sample_bg(frag_coord), 1.0);
        return;
    }

    vec2 norm_coord = normalize(glass_coord + vec2(0.0001));

    // ── Step 1: Distance from center (1 at edge, 0 at center) ────────────────
    float dist_from_center = 1.0 - clamp(inv_sdf / 0.3, 0.0, 1.0);

    // ── Step 2: Quarter-circle lens curve — models convex glass refraction ────
    // Formula: 1 − √(1 − x²)  (Snell's law approximation for curved lens)
    float distortion_curve = 1.0 - sqrt(max(0.0, 1.0 - dist_from_center * dist_from_center));

    // ── Step 3: Pixel offset in screen space ──────────────────────────────────
    vec2 offset          = distortion_curve * norm_coord * u_glass_size * u_distortion;
    vec2 distorted_coord = frag_coord - offset;

    // ── Step 4: Dynamic blur radius (more central = slightly more blur) ────────
    float blur_radius = u_blur_intensity * (1.0 - dist_from_center * 0.45);

    // ── Step 5: Chromatic aberration — edge-only, physically accurate ─────────
    // Red bends less (long λ), blue bends more (short λ) → opposite shifts
    float edge_mask   = smoothstep(0.0, 0.025, inv_sdf);
    vec2  chroma      = norm_coord * edge_mask * u_aberration;

    float r = blur_sample(distorted_coord - chroma, blur_radius).r;
    float g = blur_sample(distorted_coord,           blur_radius).g;
    float b = blur_sample(distorted_coord + chroma,  blur_radius).b;

    vec3 glass_color = vec3(r, g, b) * u_tint;

    // ── Step 6: Light effects ─────────────────────────────────────────────────
    float rim     = edge_highlight(inv_sdf, 0.015) * u_edge_glow;
    float spec    = fresnel_spec(norm_coord, normalize(vec2(-0.6, -0.8)));
    float top_lit = spec * smoothstep(0.5, 0.0, inv_sdf) * 0.25 * u_edge_glow;
    float inner   = smoothstep(0.0, 0.5, inv_sdf) * 0.05;

    glass_color = clamp(glass_color + vec3(rim + top_lit + inner), 0.0, 1.0);
    frag_color  = vec4(glass_color, 1.0);
}