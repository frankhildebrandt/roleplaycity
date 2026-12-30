// Advect broad folds and fine eddies at different speeds through the firebox.
float emberNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f*f*(3.0-2.0*f);
    return mix(mix(grain(i), grain(i+vec2(1,0)), f.x),
               mix(grain(i+vec2(0,1)), grain(i+1.0), f.x), f.y);
}

vec3 incandescent(float heat) {
    return vec3(0.013, 0.006, 0.005)
         + vec3(1.7, 0.094, 0.006) * smoothstep(0.0, 0.43, heat)
         + vec3(2.6, 1.04, 0.045) * smoothstep(0.29, 0.73, heat)
         + vec3(1.3, 2.91, 1.16) * smoothstep(0.62, 1.0, heat);
}

// UVs from examples/hearth.py are in units of hearth height. The screen sits behind the logs.
vec3 hearth(vec2 coord, float t) {
    float h = 1.0-coord.y;
    float x = coord.x;
    float fold = emberNoise(vec2(x*2.7, h*2.4-t*1.9))-.5;
    float curl = emberNoise(vec2(x*6.2+fold, h*4.3-t*3.1))-.5;
    float bend = (.08+.51*h)*fold + .12*curl;
    vec2 p = vec2((x+bend)*4.8, h*1.8-t*1.65);
    float fuel = emberNoise(vec2(x*2.9, t*.73));
    float flow = .60*emberNoise(p) + .27*emberNoise(p*2.13-vec2(curl,t*.8))
               + .13*emberNoise(p*4.37+fold);
    float heat = .42+1.25*(flow-.45)+.53*fuel-1.42*h;
    heat *= 1.0-smoothstep(.78,1.0,h);
    float bed = emberNoise(vec2(x*21.0,h*17.0));
    heat = mix(.13+.67*bed+.13*curl, heat, smoothstep(.01,.13,h));
    vec3 light = incandescent(heat);
    light += vec3(.24,.031,.003)*max(0.0,1.0-h)*(fuel+.2);
    vec2 cell = vec2(x*9.0, (h-t*.86)*2.3);
    float spark = grain(floor(cell));
    vec2 q = (fract(cell)-.5)*vec2(1.0,2.4);
    q.x += .23*sin(12.0*h+spark*37.0);
    light += vec3(3.2,1.02,.08)*step(.81,spark)*(1.0-smoothstep(.01,.104,length(q)))*(1.0-h);
    return light;
}
