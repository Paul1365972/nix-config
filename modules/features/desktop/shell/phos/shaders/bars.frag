#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float viewWidth;
    float viewHeight;
    float barCount;
    float cornerRadius;
    float outline;
    vec4 primaryColor;
    vec4 secondaryColor;
    vec4 tintColor;
    vec4 shadeColor;
    vec4 frameColor;
    mat4 bandsA;
    mat4 bandsB;
    mat4 bandsC;
    mat4 bandsD;
};

const float bandCount = 64.0;

float band(float index) {
    int slot = int(clamp(index, 0.0, bandCount - 1.0));
    int cell = slot & 15;
    mat4 block = slot < 16 ? bandsA : slot < 32 ? bandsB : slot < 48 ? bandsC : bandsD;
    return block[cell & 3][cell >> 2];
}

float barLevel(float index) {
    float span = bandCount / barCount;
    float level = 0.0;
    for (float tap = 0.125; tap < 1.0; tap += 0.25)
        level = max(level, band(floor((index + tap) * span)));
    return level;
}

vec3 barColor(float index) {
    if (outline <= 0.0)
        return mix(primaryColor.rgb, secondaryColor.rgb, (index + 0.5) / barCount);
    int turn = int(mod(index, 4.0));
    return turn == 0 ? primaryColor.rgb : turn == 1 ? secondaryColor.rgb : turn == 2 ? tintColor.rgb : shadeColor.rgb;
}

void main() {
    vec2 pixel = qt_TexCoord0 * vec2(viewWidth, viewHeight);
    float pitch = viewWidth / barCount;
    float index = min(floor(pixel.x / pitch), barCount - 1.0);
    vec2 halfSize = vec2(max(1.0, pitch * 0.3), 0.0);
    float rounding = min(cornerRadius, halfSize.x);
    halfSize.y = max(rounding + 1.5, barLevel(index) * viewHeight * 0.5);

    vec2 offset = abs(pixel - vec2((index + 0.5) * pitch, viewHeight - halfSize.y)) - halfSize + rounding;
    float edgeDistance = length(max(offset, 0.0)) + min(max(offset.x, offset.y), 0.0) - rounding;

    float body = clamp(0.5 - edgeDistance, 0.0, 1.0);
    float rim = body * clamp(edgeDistance + outline + 0.5, 0.0, 1.0) * step(0.001, outline);
    float fade = mix(0.72, 1.0, clamp((viewHeight - pixel.y) / (halfSize.y * 2.0), 0.0, 1.0));
    vec3 color = mix(barColor(index) * mix(fade, 1.0, step(0.001, outline)), frameColor.rgb, rim);

    fragColor = vec4(color * body, body) * qt_Opacity;
}
