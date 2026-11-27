precision mediump float;
varying vec2 v_texcoord;
uniform sampler2D tex;

void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    
    // Luminance
    float luma = dot(pix.rgb, vec3(0.299, 0.587, 0.114));
    
    // Augmente la saturation/vibrance
    vec3 sat = mix(vec3(luma), pix.rgb, 1.35);
    
    // Un poil de contraste en plus
    vec3 contrast = (sat - 0.5) * 1.1 + 0.5;

    gl_FragColor = vec4(contrast, pix.a);
}