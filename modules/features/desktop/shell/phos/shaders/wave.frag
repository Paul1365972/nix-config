#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float energy;
    float viewWidth;
    float viewHeight;
    vec4 primaryColor;
    vec4 secondaryColor;
    vec4 tintColor;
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

float spectrumAt(float position) {
    float scaled = clamp(position, 0.0, 1.0) * (bandCount - 1.0);
    float blend = fract(scaled);
    return mix(band(floor(scaled)), band(floor(scaled) + 1.0), blend * blend * (3.0 - 2.0 * blend));
}

float reach(float position, float layer) {
    float beat = time * 0.125;
    float mirrored = abs(position * 2.0 - 1.0);
    float taper = smoothstep(0.0, 0.1, position) * smoothstep(0.0, 0.1, 1.0 - position);
    float swell = spectrumAt(mirrored * (0.82 - layer * 0.1)) * (0.9 - layer * 0.16) * (0.55 + 0.45 * energy);
    float ripple = sin(position * (17.0 + layer * 6.0) + beat * (9.0 + layer * 4.0) + layer * 2.3) * (0.012 + 0.03 * energy);
    return max(0.0, 0.012 + layer * 0.014 + swell + ripple) * taper;
}

vec4 layerAt(vec2 pixel, float layer, vec3 color, float strength) {
    float position = pixel.x / viewWidth;
    float halfHeight = reach(position, layer) * viewHeight * 0.5;
    float slope = reach(position + 1.0 / viewWidth, layer) * viewHeight * 0.5 - halfHeight;
    float edgeDistance = (abs(pixel.y - viewHeight * 0.5) - halfHeight) / sqrt(1.0 + slope * slope);
    float alpha = max(clamp(0.5 - edgeDistance, 0.0, 1.0) * strength, clamp(1.1 - abs(edgeDistance), 0.0, 1.0));
    return vec4(color * alpha, alpha);
}

vec4 over(vec4 below, vec4 above) {
    return above + below * (1.0 - above.a);
}

void main() {
    vec2 pixel = qt_TexCoord0 * vec2(viewWidth, viewHeight);

    vec4 result = layerAt(pixel, 2.0, tintColor.rgb, 0.3);
    result = over(result, layerAt(pixel, 1.0, secondaryColor.rgb, 0.42));
    result = over(result, layerAt(pixel, 0.0, primaryColor.rgb, 0.62));

    fragColor = result * qt_Opacity;
}
