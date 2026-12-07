#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float energy;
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
const float pi = 3.14159265;

float band(float index) {
    int slot = int(clamp(index, 0.0, bandCount - 1.0));
    int cell = slot & 15;
    mat4 block = slot < 16 ? bandsA : slot < 32 ? bandsB : slot < 48 ? bandsC : bandsD;
    return block[cell & 3][cell >> 2];
}

vec3 spokeColor(float index, float sweep) {
    if (outline <= 0.0)
        return mix(primaryColor.rgb, secondaryColor.rgb, sweep);
    int turn = int(mod(index, 4.0));
    return turn == 0 ? primaryColor.rgb : turn == 1 ? secondaryColor.rgb : turn == 2 ? tintColor.rgb : shadeColor.rgb;
}

void main() {
    vec2 centred = qt_TexCoord0 * vec2(viewWidth, viewHeight) - 0.5 * vec2(viewWidth, viewHeight);
    float size = min(viewWidth, viewHeight);
    float distanceOut = length(centred);
    float sweep = 1.0 - abs(atan(centred.x, -centred.y)) / pi;

    float spokes = max(4.0, floor(barCount * 0.5));
    float index = min(floor(sweep * spokes), spokes - 1.0);
    float hub = size * (0.2 + 0.025 * energy);
    float span = size * 0.5 - hub - 2.0;
    float level = max(band(floor(index * 0.8 * bandCount / spokes)), band(floor((index + 0.5) * 0.8 * bandCount / spokes)));

    vec2 halfSize = vec2(max(1.0, pi * hub / spokes * 0.34), 0.0);
    float rounding = min(cornerRadius, halfSize.x);
    halfSize.y = max(rounding + 1.0, level * span * 0.5);

    vec2 local = vec2((sweep * spokes - index - 0.5) / spokes * pi * distanceOut, distanceOut - hub - halfSize.y);
    vec2 offset = abs(local) - halfSize + rounding;
    float edgeDistance = length(max(offset, 0.0)) + min(max(offset.x, offset.y), 0.0) - rounding;

    float body = clamp(0.5 - edgeDistance, 0.0, 1.0);
    float rim = body * clamp(edgeDistance + outline + 0.5, 0.0, 1.0) * step(0.001, outline);
    vec4 result = vec4(mix(spokeColor(index, sweep), frameColor.rgb, rim) * body, body);

    float halo = clamp(1.0 - abs(distanceOut - hub + 5.0), 0.0, 1.0) * 0.55;
    result += vec4(tintColor.rgb * halo, halo) * (1.0 - result.a);

    fragColor = result * qt_Opacity;
}
