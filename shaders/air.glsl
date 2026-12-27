// Haze glows toward the sun. The sky uses the same colour at the horizon, so hills dissolve into it.
vec3 airColor(vec3 ray) {
    float toward = max(dot(ray, skySun.xyz), 0.0);
    float glow = 0.055 * pow(toward, 5.0) + 0.13 * pow(toward, 40.0);
    return airLight + sunLight * glow * daylight();
}

// Share of the view that the air covers. Blue scatters first, fog hides all colours alike.
vec3 hazeAt(float distanceToEye) {
    float fog = weather.z;
    float reach = fogDistance > 0.0 ? fogDistance : 3140.0;
    float density = 0.00036 * (3140.0 / reach) + 0.00155 * weather.y + 0.021 * fog * fog * fog;
    float low = exp(-0.006 * max(0.0, min(position.y, eye.y)));
    density *= mix(1.0, max(0.42, low), fog);
    vec3 scatter = mix(vec3(0.72, 1.0, 1.42), vec3(1.0), clamp(fog + weather.y, 0.0, 1.0));
    vec3 fade = 1.0 - exp(-max(0.0, distanceToEye - 3.0) * density * scatter);
    return mix(fade, vec3(1.0), smoothstep(0.46 * reach, reach, distanceToEye));
}
