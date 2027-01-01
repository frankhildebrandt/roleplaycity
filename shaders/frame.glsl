// Values shared by every program of a pass. Keep the order in step with native/graphics/frame.hpp.
layout(std140) uniform Frame {
    mat4 viewProjection;    // for positions relative to origin
    mat4 shadowMatrix[3];   // from positions relative to origin to texture space
    vec4 cascade[3];        // metres per texel, texture step, metres of depth, one when filled
    vec3 origin;
    float time;
    vec3 eye;
    float fogDistance;
    vec3 sun;               // direction to the brighter of sun and moon
    float cloudShade;       // share of the sun that a cloud in the sky takes away
    vec4 skySun;            // direction to the sun, lamps
    vec4 weatherHere;       // clouds, rain, fog, wetness around the viewer
    vec2 reflectionPlane;   // height, -1 while drawing the mirror image, 1 when it holds display values, 2 for light
    int contactCount;
    int pass;               // 0 world, 1 shadow, 2 studio, 3 studio with shadow
    vec4 skylight;          // corner of the sampled block of air, one when it is ready
    float linearTarget;     // one when the pass collects light instead of display values
    float emission;         // strength of parts that glow on their own
    float polish;           // strength of highlights on dry surfaces
    float haloFade;         // share of the halo around a lamp that the bloom replaces
    mat4 previousView;      // the viewProjection of the last frame, for positions relative to the current origin
    vec2 jitter;            // shift of this frame in clip space
    float previousTime;
    float tracking;         // one when the pass records how far everything moved
    float skinDepth;        // one when light spreads inside skin
    float mirrors;          // one when smooth surfaces mirror the picture of the last frame
    float penumbra;         // width of the soft edge of a sun shadow per metre to its caster, zero for equal edges
    float windowGlow;       // one when lit windows light what stands in front of them
    vec4 glass[2];          // mirror on a wall: level direction into the room, its plane along it, share of the image,
                            // below zero for display values; center and half the size of the image on the screen
    vec4 billowView[2];     // the pictures of clouds with height: place on the map, time, share of the picture
    vec4 storm;             // place of the lightning, its light at the moment, strength of the thunderstorm
    float relief;           // one when stones and joints have depth close to the camera
    float baseThunder;      // strength of a thunderstorm above the whole world
    int frontCount;         // showers, thunderstorms and fog banks in view, zero when all places share one weather
    float ripples;          // share of small flakes among the high clouds instead of long streaks
    vec4 baseWeather;       // the weather of places that no cell reaches
    vec4 duskGlow;          // light around the low sun, haze in the air of this day from -1 to 1
    vec4 afterglow;         // light that high clouds and the sky opposite receive from a sun below the horizon, cover
                            // of the high clouds
    vec4 front[24];         // three per cell: place, radius, seconds since its birth; drift, seconds since its rain
                            // stopped, wetness; clouds, rain, fog, thunder
    vec4 contact[64];
    vec4 seaWeather;        // like baseWeather, also when all places in the picture share the weather of the viewer
    int seaFronts;          // cells that roughen the sea, the same for everyone
    float rainbow;          // strength of the bow that sunlight draws into distant rain
    float milky;            // strength of the Milky Way, zero in bright nights and towns
    float snow;             // depth of the snow on open ground from 0 to 1. Any of it means that it is cold
    vec4 moon;              // direction to the moon, its light as a share of a full one high in the sky
    float raindrops;        // one when rain leaves drops on clear panes
    float windowDay;        // one when daylight falls through clear panes into rooms
    vec2 heat;              // strength of the hot air above the ground, height of that ground
    float clothFolds;       // one when cloth gathers where a figure bends its joints
    float neon;             // one when tubes and letters light what surrounds them
    vec4 trodden[2];        // the map of trampled plants of this frame and of the last one: corner, metres per side, then
                            // its layer counted from one, zero when nothing presses on the ground
    vec4 wakes;             // the same for the rings on the water
};

// The weather at the place that is drawn, see visitWeather(). It starts out as the one around the viewer.
vec4 weather = weatherHere;
float thunder = storm.w;

#include "fronts.glsl"

// Camera matrices already emit reversed depth on SDL GPU. Only light passes need GL's depth remap.
vec4 clipPosition(vec4 p) {
#ifdef RPC_GPU
    if (pass == 1) p.z = (p.z + p.w) * 0.5;
#endif
    return p;
}

// SDL enables clip distances for every draw, including depth and cover passes.
// The image of water starts slightly below its level, the one of a mirror on a wall right before the glass.
float mirrorDistance(vec3 point) {
    if (pass != 0 || reflectionPlane.y >= 0.0) return 1.0;
    if (glass[0].xy != vec2(0.0)) return dot(point.xz, glass[0].xy) - glass[0].z - 0.004;
    return point.y + origin.y - 0.025 - reflectionPlane.x;
}
