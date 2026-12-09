#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float travel;
    float pulse;
    float presence;
    float persistence;
    float shear;
    float glow;
    float viewWidth;
    float viewHeight;
    vec4 laneLevels;
    vec4 primaryColor;
    vec4 secondaryColor;
    vec4 floorColor;
    vec4 inkColor;
    mat4 bandsA;
    mat4 bandsB;
    mat4 bandsC;
    mat4 bandsD;
    mat4 kickHits;
    mat4 snareHits;
    mat4 hatHits;
};

layout(binding = 1) uniform sampler2D history;

const float bandCount = 64.0;
const float judgeLine = 0.8;
const float farLine = 0.3;
const float farDepth = 2.4;
const float noteSpeed = 1.9;
const float laneSpan = 0.4;

float band(float index) {
    int slot = int(clamp(index, 0.0, bandCount - 1.0));
    int cell = slot & 15;
    mat4 block = slot < 16 ? bandsA : slot < 32 ? bandsB : slot < 48 ? bandsC : bandsD;
    return block[cell & 3][cell >> 2];
}

float spectrumAt(float position) {
    float scaled = clamp(position, 0.0, 1.0) * (bandCount - 1.0);
    float index = floor(scaled);
    float t = scaled - index;
    float p0 = band(index - 1.0);
    float p1 = band(index);
    float p2 = band(index + 1.0);
    float p3 = band(index + 2.0);
    return clamp(p1 + 0.5 * t * (p2 - p0 + t * (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3 + t * (3.0 * (p1 - p2) + p3 - p0))), 0.0, 1.0);
}

mat4 hitsOf(int lane) {
    return lane == 0 ? kickHits : lane == 1 ? snareHits : hatHits;
}

vec3 laneColor(int lane) {
    return lane == 0 ? primaryColor.rgb : lane == 1 ? secondaryColor.rgb : mix(primaryColor.rgb, inkColor.rgb, 0.45);
}

float laneLevel(int lane) {
    return lane == 0 ? laneLevels.x : lane == 1 ? laneLevels.y : laneLevels.z;
}

float roundedBox(vec2 offset, vec2 halfSize, float radius) {
    vec2 q = abs(offset) - halfSize + radius;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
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
    float judgeY = viewHeight * judgeLine;
    float farY = viewHeight * farLine;
    float reach = (judgeY - farY) / (1.0 - 1.0 / farDepth);
    float horizonY = judgeY - reach;
    float halfWidth = min(viewWidth * 0.4, viewHeight * 2.2);
    float centerX = viewWidth * 0.5 + (pixel.y - judgeY) * shear;
    float live = 0.55 + 0.45 * presence;
    float breath = 0.5 + 0.5 * sin(time * 1.4);

    vec4 result = vec4(0.0);

    if (pixel.y < farY + 1.0) {
        float across = (pixel.x - (pixel.y - judgeY) * shear) / viewWidth;
        float columns = 56.0;
        float local = fract(across * columns);
        float columnCenter = (floor(across * columns) + 0.5) / columns;
        float level = spectrumAt(abs(columnCenter * 2.0 - 1.0) * 0.9);
        float rise = (farY - 3.0) * (0.04 + 0.96 * level * presence);
        float top = farY - 1.0 - rise;
        float sideways = clamp(0.5 - (abs(local - 0.5) - 0.3) * viewWidth / columns, 0.0, 1.0);
        float upright = clamp(pixel.y - top + 0.5, 0.0, 1.0) * clamp(farY - 1.0 - pixel.y + 0.5, 0.0, 1.0);
        float fade = mix(0.12, 0.62, clamp((pixel.y - top) / max(rise, 1.0), 0.0, 1.0));
        result = over(result, paint(mix(secondaryColor.rgb, primaryColor.rgb, level), sideways * upright * fade * live));
    }

    if (pixel.y >= farY) {
        float z = reach / (pixel.y - horizonY);
        float depth = z - 1.0;
        float scale = halfWidth / z;
        float depthScale = reach / (z * z);
        float across = abs((pixel.x - centerX) / scale);
        float nearness = 1.0 - depth / (farDepth - 1.0);
        float fade = smoothstep(0.0, 0.2, nearness) * (depth < 0.0 ? smoothstep(viewHeight, judgeY, pixel.y) : 1.0);
        float inside = clamp(0.5 - (across - 1.0) * scale, 0.0, 1.0) * fade;
        int lane = int(min(floor((across + laneSpan * 0.5) / laneSpan), 2.0));
        vec3 tone = laneColor(lane);

        float stripe = mod(float(lane), 2.0) * 0.06;
        result = over(result, paint(mix(floorColor.rgb, tone, stripe), inside * 0.42));

        float warmth = laneLevel(lane) * exp(-max(depth, 0.0) * 1.2) * (0.25 + 0.3 * glow) * presence;
        result = over(result, paint(tone, inside * warmth));

        if (depth >= 0.0) {
            float phase = depth * 1.25 - travel * 2.4;
            float measure = abs(fract(phase + 0.5) - 0.5) / 1.25 * depthScale;
            result = over(result, paint(inkColor.rgb, inside * clamp(1.0 - measure, 0.0, 1.0) * 0.18 * live));
        }

        float innerRail = min(abs(across - laneSpan * 0.5), abs(across - laneSpan * 1.5)) * scale;
        result = over(result, paint(inkColor.rgb, clamp(1.0 - innerRail, 0.0, 1.0) * fade * 0.28 * live));

        float outerRail = abs(across - 1.0) * scale;
        float railGlow = exp(-outerRail / 5.0) * 0.45 * glow * (0.5 + pulse * 0.8);
        result = over(result, paint(primaryColor.rgb, railGlow * fade * live));
        result = over(result, paint(mix(primaryColor.rgb, inkColor.rgb, 0.35), clamp(1.6 - outerRail, 0.0, 1.0) * fade * 0.95));

        mat4 hits = hitsOf(lane);
        float flash = hits[1][0] * exp(-hits[0][0] * 7.0) * exp(-abs(depth) * 3.5);
        result = over(result, paint(tone, inside * flash * 0.7));

        float laneCenter = float(lane) * laneSpan;
        for (int slot = 0; slot < 4; slot++) {
            float age = hits[0][slot];
            float strength = hits[1][slot];
            float noteDepth = age * noteSpeed;
            if (strength <= 0.0 || noteDepth > farDepth - 1.0)
                continue;
            vec2 offset = vec2((across - laneCenter) * scale, (depth - noteDepth) * depthScale);
            vec2 halfSize = vec2(laneSpan * 0.42 * scale, max(2.5, (0.035 + 0.03 * strength) * depthScale));
            float edge = roundedBox(offset, halfSize, min(halfSize.y, 4.0 / z));
            float recede = smoothstep(farDepth - 1.0, (farDepth - 1.0) * 0.5, noteDepth);
            float body = clamp(0.5 - edge, 0.0, 1.0) * (0.6 + 0.4 * strength) * recede;
            float halo = exp(-max(edge, 0.0) / 6.0) * 0.55 * glow * strength * recede;
            result = over(result, paint(tone, halo * fade));
            result = over(result, paint(mix(tone, inkColor.rgb, 0.3 * (1.0 - clamp(abs(offset.y) / halfSize.y, 0.0, 1.0))), body * fade));
        }
    }

    float judgeAcross = abs(pixel.x - viewWidth * 0.5) / halfWidth;
    float judgeSpan = clamp(0.5 - (judgeAcross - 1.04) * halfWidth, 0.0, 1.0);
    float judgeDistance = abs(pixel.y - judgeY);
    float judgeGlow = exp(-judgeDistance / (4.0 + 6.0 * pulse)) * (0.3 + 0.6 * pulse + 0.18 * breath * (1.0 - presence)) * glow;
    result = over(result, paint(primaryColor.rgb, judgeGlow * judgeSpan));
    result = over(result, paint(inkColor.rgb, clamp(1.6 + pulse * 1.5 - judgeDistance, 0.0, 1.0) * judgeSpan));

    for (int lane = 0; lane < 3; lane++) {
        mat4 hits = hitsOf(lane);
        float age = hits[0][0];
        float strength = hits[1][0];
        if (strength <= 0.0 || age > 0.6)
            continue;
        for (int side = -1; side <= 1; side += 2) {
            if (lane == 0 && side > 0)
                continue;
            vec2 spark = vec2(viewWidth * 0.5 + float(side * lane) * laneSpan * halfWidth, judgeY);
            float distanceOut = length((pixel - spark) * vec2(1.0, 2.2));
            float radius = age * 170.0 * (0.6 + 0.4 * strength);
            float ring = clamp(1.0 - abs(distanceOut - radius) / 2.0, 0.0, 1.0) * exp(-age * 6.0) * strength;
            float flare = exp(-distanceOut / 14.0) * exp(-age * 11.0) * strength * glow;
            result = over(result, paint(laneColor(lane), ring * 0.9 + flare));
        }
    }

    if (persistence > 0.0) {
        vec4 echo = max(texture(history, qt_TexCoord0) * persistence - 0.01, 0.0);
        result = max(result, echo);
    }

    fragColor = result * qt_Opacity;
}
