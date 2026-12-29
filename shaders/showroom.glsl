// The same small colour range is used on both LODs of the tall store windows.
int shopStock() {
    ivec3 rgb = ivec3(round(tint.rgb * 255.0));
    if (rgb.r == 63 && rgb.g == 94 && rgb.b >= 96 && rgb.b <= 113) return rgb.b - 96;
    return 0;
}

// Narrow shelves repeat behind the glass. Each branch uses only the relevant product silhouette.
vec3 showroom(vec2 p, vec3 wall, vec3 paint, int stock) {
    if (stock == 10) return library(vec2(mod(p.x+2.0,4.0)-2.0, p.y), wall);
    if (stock == 17 || stock == 0) return printFrame(p - vec2(0.0, 1.77), wall);
    if (stock == 6 || stock == 7 || stock == 11 || stock == 16) return kitchenette(p, wall, paint);
    if (p.y > 2.45) return wall;
    if (stock == 9) {
        vec2 q = vec2(mod(p.x+1.02,2.04)-1.02, p.y-1.11);
        vec2 rim = vec2(abs(q.x)-0.58, q.y);
        float wheel = edgeInk(abs(length(rim)-0.34)-0.028);
        wall = mix(wall, ink, max(wheel, edgeInk(length(rim)-0.04)));
        float fork = panel(vec2(q.x-0.58+0.29*q.y,q.y),0.0,0.327,0.044,0.69);
        float frame = panel(vec2(abs(q.x-0.24+0.27*q.y)-0.34,q.y),0.0,0.22,0.055,0.44);
        frame = max(frame, panel(q,0.12,0.448,0.75,0.05));
        frame = max(frame, panel(q,-0.28,0.0,0.55,0.044));
        frame = max(frame, panel(vec2(q.x-0.86*q.y,q.y),-0.58,0.227,0.041,0.454));
        return mix(wall, rust, max(frame, fork));
    }
    vec2 gap = vec2(stock == 5 ? 0.63 : 0.47, 0.439);
    vec2 cell = vec2(p.x, p.y-1.073)/gap;
    vec2 q = (fract(cell)-vec2(0.5, 0.0))*gap;
    float pick = grain(floor(cell));
    wall = mix(wall, oak, edgeInk(q.y-0.036));
    if (pick < 0.18 || p.y < 1.089) return wall;
    vec3 dye = mix(paint, mix(rust, linen, pick), fract(4.0*pick));
    if (stock <= 4) {
        vec2 lens = vec2(abs(q.x)-0.074, 1.31*(q.y-0.205));
        float d = length(lens);
        wall = mix(wall, oak, panel(q,0.0,0.107,0.034,0.149));
        wall = mix(wall, dye, edgeInk(d-0.063));
        return mix(wall, ink, max(edgeInk(abs(d-0.061)-0.014), panel(q,0.0,0.22,0.033,0.026)));
    }
    if (stock == 5) {
        float toe = edgeInk(length((q-vec2(-0.02,0.104))*vec2(0.327,1.0))-0.07);
        float ankle = panel(vec2(q.x-0.4*q.y,q.y),0.037,0.169,0.163,0.159);
        wall = mix(wall, dye, max(toe,ankle));
        return mix(wall, ink, panel(q,0.0,0.062,0.439,0.035));
    }
    if (stock == 8 || stock == 13 || stock == 15) {
        vec2 fruit = vec2(q.x * (stock == 8 ? 0.62 : 1.0), q.y-0.156);
        return mix(wall, mix(rust, vec3(1.0,0.71,0.25), pick), edgeInk(length(fruit)-0.11));
    }
    float label = panel(q,0.0,0.153,0.117,0.054);
    wall = mix(wall, dye, panel(q,0.0,0.165,0.34,0.245));
    return mix(wall, linen, label);
}
