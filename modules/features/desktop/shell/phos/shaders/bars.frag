#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float pulse;
    float presence;
    float glow;
    float viewWidth;
    float viewHeight;
    float barCount;
    float cornerRadius;
    float outline;
    vec2 shadowOffset;
    vec4 primaryColor;
    vec4 secondaryColor;
    vec4 tintColor;
    vec4 shadeColor;
    vec4 frameColor;
    vec4 shadowColor;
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

const float bandCount = 64.0;
const float capGap = 3.0;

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

float barLevel(float index) {
    float span = bandCount / barCount;
    float level = 0.0;
    for (float tap = 0.125; tap < 1.0; tap += 0.25)
        level = max(level, band(floor((index + tap) * span)));
    float idle = (1.0 - presence) * (0.025 + 0.02 * (0.5 + 0.5 * sin(time * 1.7 - index * 0.5)));
    return max(level, idle);
}

float capLevel(float index) {
    float span = bandCount / barCount;
    float level = 0.0;
    for (float tap = 0.125; tap < 1.0; tap += 0.25)
        level = max(level, cap(floor((index + tap) * span)));
    return level;
}

vec3 barColor(float index) {
    if (outline <= 0.0)
        return mix(primaryColor.rgb, secondaryColor.rgb, (index + 0.5) / barCount);
    int turn = int(mod(index, 4.0));
    return turn == 0 ? primaryColor.rgb : turn == 1 ? secondaryColor.rgb : turn == 2 ? tintColor.rgb : shadeColor.rgb;
}

float roundedBox(vec2 offset, vec2 halfSize, float radius) {
    vec2 q = abs(offset) - halfSize + radius;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

struct Bar {
    float body;
    float cap;
    float index;
};

Bar measure(vec2 pixel) {
    float pitch = viewWidth / barCount;
    float index = clamp(floor(pixel.x / pitch), 0.0, barCount - 1.0);
    float halfWidth = max(1.0, pitch * 0.3);
    float rounding = min(cornerRadius, halfWidth);
    float room = viewHeight - capGap - 4.0 - abs(shadowOffset.y);
    float halfHeight = max(rounding + 1.5, barLevel(index) * room * 0.5);
    float centerX = (index + 0.5) * pitch;

    float capHalf = outline > 0.0 ? 2.0 : 1.5;
    float capTop = viewHeight - max(capLevel(index), barLevel(index)) * room - capGap - capHalf;

    Bar bar;
    bar.index = index;
    bar.body = roundedBox(pixel - vec2(centerX, viewHeight - halfHeight), vec2(halfWidth, halfHeight), rounding);
    bar.cap = roundedBox(pixel - vec2(centerX, capTop), vec2(halfWidth, capHalf), min(rounding, capHalf));
    return bar;
}

vec4 paint(vec3 color, float alpha) {
    float clamped = clamp(alpha, 0.0, 1.0);
    return vec4(color * clamped, clamped);
}

vec4 over(vec4 below, vec4 above) {
    return above + below * (1.0 - above.a);
}

void main() {
    vec2 pixel = qt_TexCoord0 * vec2(viewWidth, viewHeight);
    float capShown = presence * 0.95;
    vec4 result = vec4(0.0);

    if (dot(shadowOffset, shadowOffset) > 0.0) {
        Bar thrown = measure(pixel - shadowOffset);
        float shadow = max(clamp(0.5 - thrown.body, 0.0, 1.0), clamp(0.5 - thrown.cap, 0.0, 1.0) * capShown);
        result = paint(shadowColor.rgb, shadow);
    }

    Bar bar = measure(pixel);
    vec3 tone = barColor(bar.index);

    if (outline <= 0.0) {
        float halo = exp(-max(bar.body, 0.0) / 7.0) * (0.12 + 0.35 * pulse) * glow * step(0.0, bar.body);
        result = over(result, paint(tone, halo));
    }

    float body = clamp(0.5 - bar.body, 0.0, 1.0);
    float rim = body * clamp(bar.body + outline + 0.5, 0.0, 1.0) * step(0.001, outline);
    float rise = clamp((viewHeight - pixel.y) / viewHeight, 0.0, 1.0);
    vec3 fill = outline > 0.0 ? tone : mix(tone * 0.78, mix(tone, inkColor.rgb, 0.18 + 0.25 * pulse), rise);
    result = over(result, paint(mix(fill, frameColor.rgb, rim), body));

    float capBody = clamp(0.5 - bar.cap, 0.0, 1.0) * capShown;
    result = over(result, paint(outline > 0.0 ? frameColor.rgb : inkColor.rgb, capBody));

    fragColor = result * qt_Opacity;
}
