#define RPC_FIGURE
in vec3 offset;
in vec3 normal;
in vec4 tint;
in vec2 uv;
in vec2 secondary;
in vec3 fiber;
in vec3 rest;
#include "frame.glsl"
#include "projection.glsl"
#include "lamp_block.glsl"
uniform sampler2D texture0;
uniform vec4 colDiffuse;
uniform vec4 detail;
#include "surface.glsl"
uniform float soak;     // how wet the whole figure is
uniform bool cameraOwner;
#ifdef RPC_GPU
uniform float lodFade;
#endif
uniform vec4 zones[8];  // the tailor's dye and material per zone, see zones.glsl. On the face the make-up, see cosmetics.glsl
out vec4 finalColor;
#include "motion.glsl"
vec3 position;
float wetness = 0.0;     // share of water on this point, set by soakSurface()

#include "shadows.glsl"
bool skinSurface();
#include "scatter.glsl"
#include "cosmetics.glsl"
#include "skin.glsl"
#include "layers.glsl"
#include "hair.glsl"
#include "light.glsl"
#include "albedo.glsl"
#include "daylight.glsl"
#include "halls.glsl"
#include "air.glsl"
#include "surroundings.glsl"
#include "lamps.glsl"
// Keep the atlas at SDL GPU sampler 6, after the sky volume and lamp shadows.
uniform sampler2D fabricSheet;
#include "leather.glsl"
#include "fabrics.glsl"
#include "footwear.glsl"
#include "stockings.glsl"
#include "person_gloss.glsl"
#include "person_wet.glsl"
#include "folds.glsl"
#include "bones.glsl"
#ifdef RPC_GPU
uniform float lodBacking;
#else
const float lodBacking = 0.0;
#endif
#include "window_light.glsl"
#include "sheer.glsl"

// The portrait light covers a single person, with a wider penumbra than the sun.
float studioShadow(vec3 n, vec3 key) {
    vec3 shadow = (shadowMatrix[0] * vec4(offset, 1.0)).xyz;
    if (pass != 3 || any(greaterThan(abs(shadow.xy - 0.5), vec2(0.49)))) return 0.0;
    float bias = 0.00042 + 0.00078 * (1.0 - max(0.0, dot(n, key)));
    vec2 delta = vec2(0.00124, 0.0);
    const mat2 spiral = mat2(-0.73737, 0.67549, -0.67549, -0.73737);
    float result = 0.0;
    for (int i = 0; i < 24; ++i) {
        vec2 tap = shadow.xy + delta * sqrt(float(i) + 0.4);
        float depth = texture(shadowDepth, vec3(renderUV(tap), 0.0)).r;
        result += smoothstep(0.0, 0.00185, shadow.z - bias - depth);
        delta = spiral * delta;
    }
    return result / 24.0;
}

vec3 albedo(out float opacity) {
    opacity = 1.0;
    if (surface == 14) return layerColor();
    if (surface == 15) return fabricColor();
    if (surface == 18) return shoeColor();
    if (surface == 17) return texture(texture0, uv).rgb;
    if (surface == 0) return tint.rgb;
    if (surface == 19) return tuftColor(opacity);
    vec4 texel = texture(texture0, uv, hair() ? -0.65 : -0.15);
    if (texel.a < 0.04 || (pass == 1 && texel.a < 0.5)) discard;
    if ((surface == 1 || surface == 16) && pass != 1) {
        vec3 skin = skinColor(texel.rgb * colDiffuse.rgb);
        return surface == 16 ? stockingColor(skin) : skin;
    }
    if (surface == 9) {
        opacity = texel.a;
        // The reading glasses store the lenses in their own atlas quadrant.
        if (detail.w == 1.0 && uv.x > 0.5 && uv.y > 0.5) {
            if (pass == 1) discard;
            float facing = abs(dot(normalize(normal), normalize(eye - position)));
            opacity *= 0.10 + 0.55 * pow(1.0 - min(1.0, facing), 5.0);
        }
    }
    if (surface == 3) {
        if (texel.a < 0.5) discard;
        return mix(texel.rgb, vec3(dot(texel.rgb, vec3(0.26, 0.63, 0.11))), 0.24);
    }
    if (surface == 6) return lashColor(texel.a, opacity);
    if (hair()) return hairColor(texel, opacity);
    if (surface == 5) {
        float strand = dot(texel.rgb, vec3(0.25, 0.62, 0.13));
        opacity = min(1.0, texel.a * (detail.w > 0.0 ? 0.62 : 1.30));  // bleached hairs let the skin through
        return colDiffuse.rgb * (0.33 + strand * 2.0);
    }
    if (surface == 4) {
        float shade = dot(texel.rgb, vec3(0.23, 0.63, 0.14));
        vec3 fabric = secondary.x > 0.5 ? detail.rgb : colDiffuse.rgb;
        if (fabric == vec3(1)) return texel.rgb;
        return fabric * shade * (secondary.x > 0.5 ? 1.78 : 1.42);
    }
    return texel.rgb * colDiffuse.rgb;
}

// Contact shade in the fold of a neckline, stored per vertex. Light bounced between skin turns warm.
vec3 hollow() {
    if (surface == 0 || hair()) return vec3(1.0);
    return mix(skinSurface() ? vec3(0.60, 0.46, 0.41) : vec3(0.68), vec3(1.0), tint.a);
}

// Two softbox reflections on the cornea of the paired iris atlas, as bright as the light around the head.
vec3 eyeLight(vec3 rgb, vec3 base, vec3 shine) {
    vec2 pupil = uv.x > 0.5 ? vec2(0.705, 0.297) : vec2(0.295, 0.702);
    vec2 iris = uv - pupil;
    float glint = 1.0 - smoothstep(0.005, 0.018, length(iris - vec2(-0.036, -0.037)));
    glint += 0.32 * (1.0 - smoothstep(0.003, 0.012, length(iris - vec2(0.051, -0.014))));
    float radius = length(iris);
    vec3 color = mix(rgb, base, 0.14) * (0.57 + 0.39 * smoothstep(-0.066, 0.009, iris.y));
    color *= 1.0 + 0.14 * (1.0 - smoothstep(0.06, 0.11, radius));
    color = mix(vec3(0.026, 0.020, 0.017), color, smoothstep(0.032, 0.047, radius));
    return color + vec3(0.81, 0.86, 0.94) * glint * shine;
}

vec3 portrait(vec3 base, vec3 n, vec3 v) {
    vec3 key = normalize(vec3(0.65, 0.78, -0.75));
    vec3 rim = normalize(vec3(-0.74, 0.44, 0.65));
    vec3 visibility = 1.0 - (hair() ? 0.27 : 0.67) * (1.0 - besideShade(1.0 - studioShadow(n, key)));
    float diffuse = max(0.0, (dot(n, key) + 0.13) / 1.13);
    float edge = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 2.0);
    float back = max(0.0, dot(n, rim));
    vec3 bounce = vec3(0.38, 0.435, 0.49) + 0.095 * n.y;
    if (skinSurface()) {
        vec3 fill = vec3(0.42, 0.45, 0.51) + 0.061 * n.y;
        vec3 lit = skinLight(base, n, v, key, pores()) * vec3(0.71, 0.67, 0.63) * visibility;
        return softHighlights(base * fill + lit + (base + 0.31 * edge) * vec3(0.49, 0.67, 0.72) * back);
    }
    vec3 light = bounce + vec3(0.80, 0.69, 0.58) * diffuse * visibility;
    light += vec3(0.52, 0.71, 0.77) * back;
    float gloss = surface == 3 ? 0.14 : 0.022;
    float specular = pow(max(dot(n, normalize(v + key)), 0.0), surface == 3 ? 160.0 : 32.0);
    vec3 edgeColor = hair() ? base * vec3(0.23, 0.31, 0.38) : vec3(0.20, 0.30, 0.33);
    vec3 color = base * light + gloss * specular * visibility + edgeColor * edge * back;
    if (surface == 18) color += shoeGloss(n, v, key) * visibility;
    if (material() > 0) {
        color += clothShine(base, n, v, key) * visibility + 0.5 * clothShine(base, n, v, rim);
        color += fuzz(base, n, v) + clothMirror(n, v) * studioMirror(n, v);
    }
    if (leather()) color += leatherGloss(n, v, key) * visibility + 0.55 * leatherGloss(n, v, rim);
    if (hair()) color += hairSheen(base, n, v, key) * visibility + hairSheen(base, n, v, rim) * 0.64;
    return hair() ? softHighlights(color) : color;
}

// Character materials work with display values. This factor brings a middle grey to the same tone as the scene.
vec3 tone(vec3 light) {
    return display(0.214 * light) / 0.5;
}

// Skin, hair and cloth each answer to a light in their own way.
vec3 lit(vec3 base, vec3 n, vec3 v, vec3 l, float pore) {
    if (skinSurface()) return skinLight(base, n, v, l, pore);
    vec3 color = base * max(dot(n, l), 0.0);
    if (surface == 18) return color + shoeGloss(n, v, l);
    if (leather()) return color + leatherGloss(n, v, l);
    if (hair()) return color + hairSheen(base, n, v, l);
    if (!cloth()) return color;
    return color + polish * fuzz(base, n, v) * max(dot(n, l) + 0.25, 0.0) + clothShine(base, n, v, l);
}

// Prop surfaces with this tag glow on their own, for example the display of a phone.
bool unlit() {
    return surface == 0 && tint.a < 0.01;
}

// A matte, poster-coloured mannequin with a drawn contour. The canvas contains only tattoo ink.
vec3 mannequin(vec3 canvas, vec3 n, vec3 view) {
    vec3 fill = mix(vec3(0.47, 0.66, 0.70), vec3(0.90, 0.89, 0.79), colDiffuse.g);
    float d = dot(n, normalize(vec3(-0.53, 0.80, 0.32) + 0.58 * view));
    float band = 0.62 + 0.21 * smoothstep(-0.14, -0.10, d) + 0.17 * smoothstep(0.47, 0.51, d);
    vec3 color = mix(vec3(0.13, 0.20, 0.24), fill * canvas * band, smoothstep(0.10, 0.16, dot(n, view)));
    if (pass >= 2) return color;
    vec3 light = ambientLight(n, surroundings(vec3(0.0)).x) + sunLight * sunlight(n);
    vec3 haze = hazeAt(length(offset));
    return mix(color * min(tone(light), vec3(1.05)), display(airColor(-view)), haze);
}

void addLamp(LampRay ray, vec3 base, vec3 n, vec3 v, float pore, inout vec3 total, inout vec3 rgb) {
    if (ray.energy == vec3(0.0)) return;
    total += ray.energy * (0.18 + 0.82 * received(n, ray.direction));
    rgb += (0.18 * base + 0.82 * (lit(base, n, v, ray.direction, pore) + wetSheen(n, v, ray.direction))) * ray.energy;
}

#ifdef RPC_GPU
// Each pixel belongs to exactly one mesh, including in the shadow pass.
// Keep the pattern fixed between frames so a stationary camera never shimmers.
void lodCoverage() {
    float rank = fract(52.9829189 * fract(dot(floor(gl_FragCoord.xy), vec2(0.06711056, 0.00583715))));
    if ((rank < abs(lodFade)) == (lodFade > 0.0)) discard;
}
#endif

void main() {
    // Take the weave derivatives before coverage discards and the per-light visibility branches.
    clothWeft = dFdy(offset) * dFdx(rest.y) - dFdx(offset) * dFdy(rest.y);
#ifdef RPC_GPU
    bool softLayer = surface == 6 || surface == 8 || surface == 19;
    if (lodFade != 0.0 && (!softLayer || pass == 1)) lodCoverage();
#endif
    recordMotion(true, cameraOwner);
    recordAlbedo(vec3(0.0), 1.0);
    position = offset + origin;
    setDaylight(position.xz);
    dimHalls();
    float opacity;
    vec3 base = albedo(opacity);
#ifdef RPC_GPU
    if (softLayer) opacity *= 1.0 - lodFade;
#endif
    if (pass == 1) {
        finalColor = vec4(1.0);
        return;
    }
    base *= hollow();
    vec3 n = normalize(normal);
    if (surface != 0 && !gl_FrontFacing && !hair()) n = -n;
    showBones(base, n);
    feelSkin(n);
    foldCloth(base, n);
    if (leather()) n = leatherNormal(n);
    vec3 v = -normalize(offset);
    if (hair()) shadeHair(base, n, v);
    clothSurface(base, n);
    if ((surface == 1 && (detail.w == -64.0 || detail.w == -128.0)) || clothCode() >= 192) showBelow(base, n, v);
    else if (holed()) opacity = openStitches(base);
    else if (sheer() && !openwork(material())) showBelow(base, n, v);
    if (surface == 17) {
        finalColor = developed(mannequin(base, n, v), 1.0, airLight);
        return;
    }
    if (pass >= 2) {
        vec3 color = portrait(base, n, v);
        if (surface == 3) color = eyeLight(color, base, vec3(1.0));
        finalColor = vec4(color, opacity);
        return;
    }
    soakSurface(base, n);
    vec2 around = surroundings(vec3(0.0));
    float open = around.x;
    sheltered = around.y * (1.0 - open);
    vec3 key = sunLight * besideShade(sunlight(n)), glow = sunLight * sunThrough(n);
    float grain = skinSurface() || cloth() ? pores() : 0.0, pore = skinSurface() ? grain : 0.0;
    if (!hair() && max(polish, wetness) > 0.0) n = dented(n, 0.00009 * polish * grain + 0.00035 * beads());
    vec3 dome = ambientLight(n, open) * gorge(around, length(offset));
    vec3 total = dome + key * received(n, sun) + glow;
    vec3 rgb = base * (dome + glow) + (lit(base, n, v, sun, pore) + wetSheen(n, v, sun)) * key + wetMirror(n, v, open);
    if (polish > 0.0) rgb += surroundingGloss(base, n, v, open);
    LampRay daylight = daylightRay();
    float lamps = lampsBeside(daylight);
    uvec4 nearby = lampsNearby();
    if (lampAt(nearby, 0) != 255) {
        LampView view = lampView();
        for (int i = 0; i < 16; i += 2) {
            int a = lampAt(nearby, i);
            if (a == 255) break;
            int b = lampAt(nearby, i + 1);
            LampRay first, second;
            lampPair(a, b, n, view, first, second);
            first.energy *= lamps;
            second.energy *= lamps;
            addLamp(first, base, n, v, pore, total, rgb);
            if (b == 255) break;
            addLamp(second, base, n, v, pore, total, rgb);
        }
    }
    addLamp(windowRay(), base, n, v, pore, total, rgb);
    addLamp(daylight, base, n, v, pore, total, rgb);
    addLamp(LampRay(n, neonLight(n), vec3(0.0)), base, n, v, pore, total, rgb);
    rgb *= tone(total) / max(total, 0.0001);
    if (unlit()) rgb = tint.rgb;
    if (skinSurface() || hair()) rgb = softHighlights(rgb);
    if (surface == 3) rgb = eyeLight(rgb, base, mix(vec3(1.0), min(tone(1.6 * total), vec3(1.0)), polish));
    vec3 haze = hazeAt(length(offset));
    if (!unlit()) recordAlbedo(0.8 * base * base * (1.0 - haze), opacity);
    finalColor = developed(mix(rgb, display(airColor(-v)), haze), opacity, airLight);
}
