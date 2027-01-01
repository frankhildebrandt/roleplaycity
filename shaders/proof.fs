#version 330

#include "projection.glsl"
#include "tone.glsl"
#include "beyond_white.glsl"
#include "view_depth.glsl"
#include "confusion.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D texture0; // the light of the whole exposure, or display values of one frame without RPC_GPU
uniform sampler2D depthMap;
uniform vec3 balance;       // see native/graphics/proof.hpp for this and the next five
uniform float vignette;
uniform vec2 frame;
uniform vec2 shift;
uniform float grain;
uniform float peaking;
uniform vec2 depthScale;
uniform float focus;
uniform float aperture;     // see confusion.glsl, one is the largest disc that still looks sharp
uniform bool glowing;       // the display can show light beyond white, so alpha tells how far a pixel goes there

const vec3 signal = vec3(1.0, 0.62, 0.10);

vec3 lightAt(vec2 uv) {
    vec3 found = textureLod(texture0, renderUV(uv), 0.0).rgb;
#ifdef RPC_GPU
    return found;
#else
    return undisplay(found);
#endif
}

float speck(vec2 cell) {
    vec3 p = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973));
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

// Smooth noise around zero.
float clump(vec2 p) {
    vec2 cell = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(speck(cell), speck(cell + vec2(1.0, 0.0)), f.x),
               mix(speck(cell + vec2(0.0, 1.0)), speck(cell + 1.0), f.x), f.y) - 0.5;
}

// Grain belongs to the photograph and not to its pixels, so it keeps its size in every resolution. Film shows it most
// in the middle tones. Neither deep black nor white has any.
float grainAt(vec2 place, float tone) {
    float pattern = clump(540.0 * place) + 0.8 * clump(mat2(0.8, 0.6, -0.6, 0.8) * place * 1060.0 + 71.0);
    return grain * pattern * sqrt(max(4.0 * tone * (1.0 - tone), 0.0)) * (1.2 - 0.5 * tone);
}

// The edge of something sharp. What is out of focus has no fine steps left and lies outside the sharp zone as well.
float sharpness(vec2 uv) {
    float blur = abs(confusion(viewDepth(textureLod(depthMap, renderUV(uv), 0.0).r, depthScale.x, depthScale.y), focus, aperture));
    vec2 pixel = 1.0 / vec2(textureSize(texture0, 0));
    vec3 across = display(lightAt(uv + vec2(pixel.x, 0.0))) - display(lightAt(uv - vec2(pixel.x, 0.0)));
    vec3 along = display(lightAt(uv + vec2(0.0, pixel.y))) - display(lightAt(uv - vec2(0.0, pixel.y)));
    float edge = sqrt(dot(across, across) + dot(along, along));
    return smoothstep(0.12, 0.30, edge) * (1.0 - smoothstep(0.6, 1.0, blur));
}

// Turn the collected light into a picture. Light falls off towards the corners before the film sees it.
void main() {
    vec2 size = vec2(textureSize(texture0, 0)) * frame;
    vec2 place = (fragTexCoord + shift - 0.5) / frame * vec2(size.x / size.y, 1.0);
    float reach = dot(place, place) * 4.0 / (1.0 + size.x * size.x / (size.y * size.y));
    vec3 color = display(lightAt(fragTexCoord) * balance * (1.0 - vignette * reach * (1.5 - 0.5 * reach)));
    if (grain > 0.0) color = clamp(color + grainAt(place, luma(color)), 0.0, 1.0);
    if (peaking > 0.0) color = mix(color, signal, peaking * sharpness(fragTexCoord));
    finalColor = vec4(color, glowing ? 1.0 - beyondWhite(color) : 1.0);
}
