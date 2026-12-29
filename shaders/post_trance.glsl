// Tilt and bend the view of an intoxicated player around the centre. Lengths are shares of the picture height.
vec2 tranceUV(vec2 uv, float aspect) {
    vec2 p = (uv - 0.5) * vec2(aspect, 1.0) * tone.w;
    float s = sin(drift.x), c = cos(drift.x);
    p = vec2(c * p.x - s * p.y, s * p.x + c * p.y);
    p += drift.z * vec2(sin(7.0 * p.y + drift.w), cos(5.0 * p.x + drift.w));
    return p / vec2(aspect, 1.0) + 0.5;
}

// Lay a second image over the first, split the colours towards the rim and tone the result. The three terms that
// change the brightness stay constant over time.
vec3 tranceColor(vec2 uv, vec3 color, vec2 size) {
    vec2 height = vec2(size.y / size.x, 1.0);
    if (drift.y > 0.0) color = mix(color, colorAt(uv + drift.y * vec2(1.0, 0.22) * height), 0.42);
    vec2 middle = uv - 0.5;
    if (veil.x > 0.0) {
        vec3 center = colorAt(uv);
        color.r += 0.8 * (colorAt(uv - veil.x * middle).r - center.r);
        color.b += 0.8 * (colorAt(uv + veil.x * middle).b - center.b);
    }
    color = mix(vec3(luma(color)), color, 1.0 + veil.w) * (1.0 + tone.rgb);
    color = mix(color, vec3(0.66) + 0.5 * tone.rgb, veil.z);
    return clamp(color * (1.0 - veil.y * smoothstep(0.28, 0.80, length(middle))), 0.0, 1.0);
}
