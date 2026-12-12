#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float viewWidth;
    float viewHeight;
    float dots;
    vec4 beam;
};

layout(binding = 1) uniform sampler2D source;

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 pixels = uv * vec2(viewWidth, viewHeight);
    float reveal;
    float glow;
    if (dots > 0.5) {
        float wave = progress * 1.24 - (uv.x * 0.76 + uv.y * 0.24);
        float radius = clamp(wave / 0.24, 0.0, 1.0) * 0.78;
        float distanceToEdge = length(fract(pixels / 28.0) - 0.5) - radius;
        reveal = 1.0 - smoothstep(-0.02, 0.02, distanceToEdge);
        glow = (1.0 - smoothstep(0.01, 0.06, abs(distanceToEdge))) * smoothstep(0.0, 0.12, radius);
    } else {
        float edge = progress * (viewHeight + 48.0) - 24.0 - pixels.y;
        reveal = smoothstep(-1.0, 1.0, edge);
        glow = exp(-abs(edge) * 0.32) * 0.85;
    }
    fragColor = mix(texture(source, uv) * reveal, beam, glow) * qt_Opacity;
}
