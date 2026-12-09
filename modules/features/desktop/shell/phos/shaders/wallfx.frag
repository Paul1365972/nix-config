#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float mode;
    float viewWidth;
    float viewHeight;
    float seed;
    float shear;
    vec4 accentColor;
};

layout(binding = 1) uniform sampler2D previousTexture;
layout(binding = 2) uniform sampler2D nextTexture;

float hash21(vec2 point) {
    point = fract(point * vec2(123.34, 456.21));
    point += dot(point, point + 45.32);
    return fract(point.x * point.y);
}

float valueNoise(vec2 point) {
    vec2 cell = floor(point);
    vec2 fraction = fract(point);
    fraction = fraction * fraction * (3.0 - 2.0 * fraction);
    float a = hash21(cell);
    float b = hash21(cell + vec2(1.0, 0.0));
    float c = hash21(cell + vec2(0.0, 1.0));
    float d = hash21(cell + vec2(1.0, 1.0));
    return mix(mix(a, b, fraction.x), mix(c, d, fraction.x), fraction.y);
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec4 previousSample = texture(previousTexture, uv);
    vec4 nextSample = texture(nextTexture, uv);

    if (mode > 0.5) {
        float diagonal = uv.x - (0.5 - uv.y) * abs(shear) * viewHeight / max(viewWidth, 1.0);
        float edge = progress * 1.24 - 0.12;
        float reveal = smoothstep(edge + 0.014, edge - 0.014, diagonal);
        float beam = exp(-abs(diagonal - edge) * 58.0) * sin(clamp(progress, 0.0, 1.0) * 3.14159);
        vec3 combined = mix(previousSample.rgb, nextSample.rgb, reveal);
        combined = mix(combined, accentColor.rgb, clamp(beam * 0.85, 0.0, 0.85));
        fragColor = vec4(combined, 1.0) * qt_Opacity;
        return;
    }

    vec2 resolution = max(vec2(viewWidth, viewHeight), vec2(1.0));
    float cellSize = 4.0;
    vec2 cell = floor((uv * resolution) / cellSize);
    vec2 grid = resolution / cellSize;
    vec2 cellUv = (cell + 0.5) / grid;

    float aspect = resolution.x / resolution.y;
    vec2 warped = cellUv * vec2(aspect, 1.0);
    float n1 = valueNoise(warped * 5.0 + seed * 0.37);
    float n2 = valueNoise(warped * 14.0 - seed * 0.61);
    float grain = hash21(cell + seed * 13.7);
    float warpOffset = (n1 * 0.16 + n2 * 0.075 + grain * 0.045);

    float arrival = 10.0;
    for (int index = 0; index < 7; index++) {
        float fi = float(index);
        vec2 origin = vec2(
            0.08 + 0.84 * hash21(vec2(fi * 3.1 + seed, seed * 1.7 + fi)),
            0.10 + 0.80 * hash21(vec2(fi * 7.3 + seed * 2.1, fi * 1.9))
        );
        float startDelay = 0.22 * hash21(vec2(fi * 5.7, seed + 4.3));
        vec2 delta = (cellUv - origin) * vec2(aspect, 1.0);
        float distanceValue = length(delta) + warpOffset;
        arrival = min(arrival, startDelay + distanceValue * 0.82);
    }

    float normalized = clamp((arrival - 0.08) / 0.82, 0.0, 1.0);
    float sweep = progress * 1.12;
    float elapsed = sweep - normalized;

    vec3 color = previousSample.rgb;
    if (elapsed >= 0.0) {
        float life = 0.055;
        if (elapsed < life) {
            float glow = 1.0 - (elapsed / life);
            vec3 ember = mix(accentColor.rgb, vec3(1.0), glow * 0.35);
            color = mix(nextSample.rgb, ember, glow * 0.92);
        } else {
            color = nextSample.rgb;
        }
    } else if (elapsed > -0.028 && grain > 0.955 && progress > 0.03 && progress < 0.97) {
        color = mix(previousSample.rgb, accentColor.rgb, 0.85);
    }

    fragColor = vec4(color, 1.0) * qt_Opacity;
}
