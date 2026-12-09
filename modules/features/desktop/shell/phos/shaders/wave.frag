#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float energy;
    float pulse;
    float presence;
    float persistence;
    float kickAge;
    float kickStrength;
    float glow;
    float viewWidth;
    float viewHeight;
    vec4 primaryColor;
    vec4 secondaryColor;
    vec4 tintColor;
    vec4 frameColor;
    mat4 bandsA;
    mat4 bandsB;
    mat4 bandsC;
    mat4 bandsD;
};

layout(binding = 1) uniform sampler2D history;

const float bandCount = 64.0;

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

float reach(float position, float layer) {
    float beat = time * 0.125;
    float mirrored = abs(position * 2.0 - 1.0);
    float taper = smoothstep(0.0, 0.1, position) * smoothstep(0.0, 0.1, 1.0 - position);
    float swell = spectrumAt(mirrored * (0.82 - layer * 0.1)) * (0.9 - layer * 0.16) * (0.55 + 0.45 * energy) * presence;
    float ripple = sin(position * (17.0 + layer * 6.0) + beat * (9.0 + layer * 4.0) + layer * 2.3) * (0.008 + 0.03 * energy * presence);
    float spread = abs(position - 0.5) * viewWidth;
    float front = kickAge * viewWidth * 0.8;
    float shock = exp(-pow((spread - front) / 60.0, 2.0)) * exp(-kickAge * 2.8) * kickStrength * (0.22 - layer * 0.05);
    return max(0.0, 0.012 + layer * 0.014 + swell + ripple + shock) * taper;
}

vec4 layerAt(vec2 pixel, float layer, vec3 color, float strength) {
    float position = pixel.x / viewWidth;
    float halfHeight = reach(position, layer) * viewHeight * 0.5;
    float slope = reach(position + 1.0 / viewWidth, layer) * viewHeight * 0.5 - halfHeight;
    float edgeDistance = (abs(pixel.y - viewHeight * 0.5) - halfHeight) / sqrt(1.0 + slope * slope);
    float body = clamp(0.5 - edgeDistance, 0.0, 1.0) * strength;
    float rim = clamp(1.1 - abs(edgeDistance), 0.0, 1.0);
    float bloom = exp(-max(edgeDistance, 0.0) / (4.0 + 8.0 * pulse)) * (0.1 + 0.35 * pulse) * glow * step(0.0, edgeDistance);
    vec3 rimColor = mix(color, frameColor.rgb, step(glow, 0.9) * 0.7);
    vec4 result = vec4(color * bloom, bloom);
    result = vec4(color * body, body) + result * (1.0 - body);
    return vec4(rimColor * rim, rim) + result * (1.0 - rim);
}

vec4 over(vec4 below, vec4 above) {
    return above + below * (1.0 - above.a);
}

void main() {
    vec2 pixel = qt_TexCoord0 * vec2(viewWidth, viewHeight);

    vec4 result = layerAt(pixel, 2.0, tintColor.rgb, 0.3);
    result = over(result, layerAt(pixel, 1.0, secondaryColor.rgb, 0.42));
    result = over(result, layerAt(pixel, 0.0, primaryColor.rgb, 0.62));

    if (persistence > 0.0) {
        vec2 echoAt = vec2(qt_TexCoord0.x, 0.5 + (qt_TexCoord0.y - 0.5) * 0.982);
        vec4 echo = max(texture(history, echoAt) * persistence - 0.01, 0.0);
        result = max(result, echo);
    }

    fragColor = result * qt_Opacity;
}
