#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float viewWidth;
    float viewHeight;
    float shear;
    vec4 beam;
};

layout(binding = 1) uniform sampler2D source;

void main() {
    vec2 uv = qt_TexCoord0;
    float diagonal = uv.x - (0.5 - uv.y) * abs(shear) * viewHeight / max(viewWidth, 1.0);
    float edge = progress * 1.24 - 0.12;
    float reveal = smoothstep(edge + 0.014, edge - 0.014, diagonal);
    float glow = min(exp(-abs(diagonal - edge) * 58.0) * sin(clamp(progress, 0.0, 1.0) * 3.14159) * 0.85, 0.85);
    vec4 revealed = texture(source, uv) * reveal;
    fragColor = (revealed * (1.0 - glow) + vec4(beam.rgb, 1.0) * glow) * qt_Opacity;
}
