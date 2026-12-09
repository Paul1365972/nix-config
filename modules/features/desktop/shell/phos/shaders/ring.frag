#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float pulse;
    float presence;
    float persistence;
    float kickAge;
    float kickStrength;
    float glow;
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
    vec4 inkColor;
    mat4 bandsA;
    mat4 bandsB;
    mat4 bandsC;
    mat4 bandsD;
    mat4 capsA;
    mat4 capsB;
    mat4 capsC;
    mat4 capsD;
};

layout(binding = 1) uniform sampler2D history;

const float bandCount = 64.0;
const float pi = 3.14159265;

float band(float index) {
    int slot = int(clamp(index, 0.0, bandCount - 1.0));
    int cell = slot & 15;
    mat4 block = slot < 16 ? bandsA : slot < 32 ? bandsB : slot < 48 ? bandsC : bandsD;
    return block[cell & 3][cell >> 2];
}

float cap(float index) {
    int slot = int(clamp(index, 0.0, bandCount - 1.0));
    int cell = slot & 15;
    mat4 block = slot < 16 ? capsA : slot < 32 ? capsB : slot < 48 ? capsC : capsD;
    return block[cell & 3][cell >> 2];
}

vec3 spokeColor(float index, float sweep) {
    if (outline <= 0.0)
        return mix(primaryColor.rgb, secondaryColor.rgb, sweep);
    int turn = int(mod(index, 4.0));
    return turn == 0 ? primaryColor.rgb : turn == 1 ? secondaryColor.rgb : turn == 2 ? tintColor.rgb : shadeColor.rgb;
}

vec4 paint(vec3 color, float alpha) {
    float clamped = clamp(alpha, 0.0, 1.0);
    return vec4(color * clamped, clamped);
}

vec4 over(vec4 below, vec4 above) {
    return above + below * (1.0 - above.a);
}

void main() {
    vec2 centred = qt_TexCoord0 * vec2(viewWidth, viewHeight) - 0.5 * vec2(viewWidth, viewHeight);
    float size = min(viewWidth, viewHeight);
    float distanceOut = length(centred);
    float sweep = 1.0 - abs(atan(centred.x, -centred.y)) / pi;
    float breath = 0.5 + 0.5 * sin(time * 1.3);

    float spokes = max(4.0, floor(barCount * 0.5));
    float index = min(floor(sweep * spokes), spokes - 1.0);
    float hub = size * (0.2 + 0.03 * pulse);
    float span = size * 0.5 - hub - 6.0;
    float first = floor(index * 0.8 * bandCount / spokes);
    float second = floor((index + 0.5) * 0.8 * bandCount / spokes);
    float idle = (1.0 - presence) * (0.03 + 0.025 * (0.5 + 0.5 * sin(time * 1.6 - index * 0.7)));
    float level = max(max(band(first), band(second)), idle);
    float peak = max(cap(first), cap(second));

    vec2 halfSize = vec2(max(1.0, pi * hub / spokes * 0.34), 0.0);
    float rounding = min(cornerRadius, halfSize.x);
    halfSize.y = max(rounding + 1.0, level * span * 0.5);

    float across = (sweep * spokes - index - 0.5) / spokes * pi * distanceOut;
    vec2 local = vec2(across, distanceOut - hub - halfSize.y);
    vec2 offset = abs(local) - halfSize + rounding;
    float edgeDistance = length(max(offset, 0.0)) + min(max(offset.x, offset.y), 0.0) - rounding;

    vec4 result = vec4(0.0);

    float shockRadius = hub + kickAge * size * 0.75;
    float shock = clamp(1.6 - abs(distanceOut - shockRadius), 0.0, 1.0) * exp(-kickAge * 3.0) * kickStrength;
    float shockGlow = exp(-abs(distanceOut - shockRadius) / 7.0) * exp(-kickAge * 3.0) * kickStrength * 0.45 * glow;
    result = over(result, paint(primaryColor.rgb, shockGlow));
    result = over(result, paint(mix(primaryColor.rgb, inkColor.rgb, 0.4), shock));

    float bloom = exp(-max(edgeDistance, 0.0) / (5.0 + 8.0 * pulse)) * (0.1 + 0.35 * pulse) * glow * step(0.0, edgeDistance);
    vec3 tone = spokeColor(index, sweep);
    result = over(result, paint(tone, bloom));

    float body = clamp(0.5 - edgeDistance, 0.0, 1.0);
    float rim = body * clamp(edgeDistance + outline + 0.5, 0.0, 1.0) * step(0.001, outline);
    result = over(result, paint(mix(tone, frameColor.rgb, rim), body));

    float tipRadius = hub + max(peak, level) * span + 4.0;
    float tip = clamp(2.0 - length(vec2(across, distanceOut - tipRadius)), 0.0, 1.0) * presence * step(0.02, peak);
    result = over(result, paint(outline > 0.0 ? frameColor.rgb : inkColor.rgb, tip));

    float halo = clamp(1.0 - abs(distanceOut - hub + 5.0), 0.0, 1.0) * (0.45 + 0.2 * breath * (1.0 - presence) + 0.35 * pulse);
    result = over(result, paint(tintColor.rgb, halo));

    if (persistence > 0.0) {
        vec4 echo = max(texture(history, 0.5 + (qt_TexCoord0 - 0.5) * 0.975) * persistence - 0.01, 0.0);
        result = max(result, echo);
    }

    fragColor = result * qt_Opacity;
}
