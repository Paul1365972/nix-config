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

float ribbonSpectrum(float position, float ribbonIndex) {
    float mirrored = abs(position * 2.0 - 1.0);
    return spectrumAt(mirrored * (0.72 + ribbonIndex * 0.09));
}

float shockwave(float position, float ribbonIndex) {
    float spread = abs(position - 0.5) * viewWidth;
    float front = kickAge * viewWidth * 0.85;
    float envelope = exp(-pow((spread - front) / 80.0, 2.0)) * exp(-kickAge * 2.6) * kickStrength;
    return sin((spread - front) * 0.05) * envelope * (0.07 - ribbonIndex * 0.012);
}

float ribbonCenter(float position, float ribbonIndex) {
    float beat = time * 0.125;
    float drift = sin(position * (4.0 + ribbonIndex * 1.7) + beat * (5.0 + ribbonIndex * 2.0) + ribbonIndex * 1.9) * 0.034
        + sin(position * (9.0 - ribbonIndex * 1.1) - beat * (3.0 + ribbonIndex)) * 0.017;
    float lift = ribbonSpectrum(position, ribbonIndex) * (0.36 + ribbonIndex * 0.06) * (0.45 + 0.55 * energy) * presence;
    return 0.84 - ribbonIndex * 0.07 + drift - lift + shockwave(position, ribbonIndex);
}

float halftone(vec2 pixel) {
    float pitch = 7.0;
    vec2 rotated = mat2(0.7071, -0.7071, 0.7071, 0.7071) * pixel;
    vec2 cell = fract(rotated / pitch) - 0.5;
    return clamp((0.36 - length(cell)) * pitch + 0.5, 0.0, 1.0);
}

vec4 ribbon(vec2 pixel, float ribbonIndex, vec3 color, float dotted) {
    float position = pixel.x / viewWidth;
    float center = ribbonCenter(position, ribbonIndex) * viewHeight;
    float slope = ribbonCenter(position + 1.0 / viewWidth, ribbonIndex) * viewHeight - center;
    float halfThickness = viewHeight * (0.03 + ribbonIndex * 0.004 + ribbonSpectrum(position, ribbonIndex) * 0.04 * energy * presence);
    float edgeDistance = (abs(pixel.y - center) - halfThickness) / sqrt(1.0 + slope * slope);

    float body = clamp(0.5 - edgeDistance, 0.0, 1.0);
    float rim = clamp(1.25 - abs(edgeDistance), 0.0, 1.0);
    float fill = mix(0.46, 0.16 + 0.7 * halftone(pixel), dotted);
    float bloom = exp(-max(edgeDistance, 0.0) / (5.0 + 9.0 * pulse)) * (0.12 + 0.4 * pulse) * glow * (1.0 - body);
    vec3 rimColor = mix(color, frameColor.rgb, step(glow, 0.9) * 0.8);

    vec4 layer = vec4(color * bloom, bloom);
    layer = vec4(color * body * fill, body * fill) + layer * (1.0 - body * fill);
    return vec4(rimColor * rim, rim) + layer * (1.0 - rim);
}

vec4 over(vec4 below, vec4 above) {
    return above + below * (1.0 - above.a);
}

void main() {
    vec2 pixel = qt_TexCoord0 * vec2(viewWidth, viewHeight);

    vec4 result = ribbon(pixel, 3.0, mix(primaryColor.rgb, secondaryColor.rgb, 0.5), 0.0);
    result = over(result, ribbon(pixel, 2.0, tintColor.rgb, 1.0));
    result = over(result, ribbon(pixel, 1.0, secondaryColor.rgb, 0.0));
    result = over(result, ribbon(pixel, 0.0, primaryColor.rgb, 0.0));

    if (persistence > 0.0) {
        vec4 echo = max(texture(history, qt_TexCoord0 + vec2(0.0, 0.9 / viewHeight)) * persistence - 0.01, 0.0);
        result = max(result, echo);
    }

    fragColor = result * qt_Opacity;
}
