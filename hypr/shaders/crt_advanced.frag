#version 300 es
precision highp float;

in vec2 v_texcoord;
out vec4 fragColor;

uniform sampler2D tex;

// Ajustements de l'effet
const float scanline_strength = 0.25;
const float distortion_curve  = 0.04;

vec2 radialDistortion(vec2 coord) {
    vec2 cc = coord - vec2(0.5, 0.5);
    float dist = dot(cc, cc);
    return coord + cc * dist * distortion_curve;
}

void main() {
    // 1. Courbure de l'écran CRT
    vec2 distorted_coord = radialDistortion(v_texcoord);
    
    // Bords noirs en dehors de la courbure
    if (distorted_coord.x < 0.0 || distorted_coord.x > 1.0 || 
        distorted_coord.y < 0.0 || distorted_coord.y > 1.0) {
        fragColor = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    // 2. Couleur de base
    vec4 col = texture(tex, distorted_coord);

    // 3. Scanlines horizontales
    float scanline = sin(distorted_coord.y * 1000.0) * scanline_strength;
    col.rgb -= scanline;

    // 4. Vignettage (assombrissement des coins)
    vec2 uv = distorted_coord - vec2(0.5);
    float dist = length(uv);
    col.rgb *= (1.0 - dist * 0.4);

    fragColor = col;
}