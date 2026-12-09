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
    float glow;
    float viewWidth;
    float viewHeight;
    vec4 primaryColor;
    vec4 secondaryColor;
    vec4 tintColor;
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
const float columns = 48.0;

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

float traceAt(float position) {
    float idle = (1.0 - presence) * 0.006 * sin(position * 38.0 + time * 2.1);
    return spectrumAt(position) * presence + idle;
}

vec4 paint(vec3 color, float alpha) {
    float clamped = clamp(alpha, 0.0, 1.0);
    return vec4(color * clamped, clamped);
}

vec4 over(vec4 below, vec4 above) {
    return above + below * (1.0 - above.a);
}

float gridLine(float coordinate, float pitch) {
    float distanceOut = abs(fract(coordinate / pitch + 0.5) - 0.5) * pitch;
    return clamp(1.0 - distanceOut, 0.0, 1.0);
}

void main() {
    vec2 pixel = qt_TexCoord0 * vec2(viewWidth, viewHeight);
    float inset = 6.0;
    vec2 frameSize = vec2(viewWidth, viewHeight) - 2.0 * inset;
    vec2 local = pixel - inset;
    bool framed = all(greaterThanEqual(local, vec2(-0.5))) && all(lessThanEqual(local, frameSize + 0.5));
    float baseline = viewHeight * 0.9;
    float span = viewHeight * 0.74;

    vec4 result = vec4(0.0);

    if (framed) {
        float dotted = step(0.5, fract(dot(pixel, vec2(1.0)) / 4.0));
        float grid = max(gridLine(local.x, frameSize.x / 10.0), gridLine(local.y, frameSize.y / 4.0)) * dotted;
        result = over(result, paint(tintColor.rgb, grid * 0.09));
        float axis = clamp(1.0 - abs(pixel.y - baseline), 0.0, 1.0);
        float ticks = step(abs(fract(local.x / (frameSize.x / 50.0) + 0.5) - 0.5) * (frameSize.x / 50.0), 0.6) * step(abs(pixel.y - baseline), 3.0);
        result = over(result, paint(tintColor.rgb, max(axis * 0.22, ticks * 0.3)));
    }

    vec2 corner = min(abs(local), abs(frameSize - local));
    float bracket = (step(corner.x, 1.2) * step(corner.y, 12.0) + step(corner.y, 1.2) * step(corner.x, 12.0)) * float(framed);
    result = over(result, paint(tintColor.rgb, min(bracket, 1.0) * 0.6));

    float position = pixel.x / viewWidth;
    float level = traceAt(position);
    float traceY = baseline - level * span;
    float slope = (traceAt(position + 1.0 / viewWidth) - level) * span;
    float distanceOut = abs(pixel.y - traceY) / sqrt(1.0 + slope * slope);

    float beamX = fract(time / 3.2) * viewWidth;
    float sweep = 1.0 - presence * 0.85;
    float beam = mix(1.0, 0.35 + 1.4 * exp(-abs(pixel.x - beamX) / 26.0), sweep);
    float scanline = 0.86 + 0.14 * step(0.5, fract(pixel.y / 3.0));

    if (pixel.y > traceY && pixel.y < baseline) {
        float depthIn = (pixel.y - traceY) / max(baseline - traceY, 1.0);
        result = over(result, paint(primaryColor.rgb, (1.0 - depthIn) * 0.12 * presence * scanline));
    }

    float halo = (exp(-distanceOut / 4.0) * 0.5 + exp(-distanceOut / 16.0) * 0.2) * glow * (0.75 + pulse * 0.6) * beam * scanline;
    result = over(result, paint(primaryColor.rgb, halo));
    result = over(result, paint(inkColor.rgb, clamp(1.3 - distanceOut, 0.0, 1.0) * min(beam, 1.0) * (0.55 + 0.45 * presence)));

    float column = floor(position * columns);
    float columnLocal = abs(fract(position * columns) - 0.5) * viewWidth / columns;
    float capLevel = cap(((column + 0.5) / columns) * (bandCount - 1.0));
    float capY = baseline - capLevel * span - 3.0;
    float capMark = clamp(3.5 - columnLocal, 0.0, 1.0) * clamp(1.2 - abs(pixel.y - capY), 0.0, 1.0) * presence * step(0.02, capLevel);
    result = over(result, paint(mix(inkColor.rgb, secondaryColor.rgb, 0.4), capMark * 0.9));

    if (persistence > 0.0) {
        vec4 echo = max(texture(history, qt_TexCoord0) * persistence - 0.01, 0.0);
        echo.rgb = mix(echo.rgb, secondaryColor.rgb * echo.a, 0.1);
        result = max(result, echo);
    }

    fragColor = result * qt_Opacity;
}
