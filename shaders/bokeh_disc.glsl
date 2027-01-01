// The disc that a point of light becomes in a lens, shared by the passes in half resolution.
#include "projection.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;        // light times cover, cover
uniform sampler2D layer;    // from bokeh_split.fs
uniform float reach;        // largest radius of a disc in pixels of the layer
uniform float squeeze;      // how much the rim narrows the discs in the corners, zero for a photograph

const float ownFigure = 1.5; // any larger confusion marks the camera owner

// The rim of a lens cuts into light from the side, so discs get narrower towards the corners of the picture.
vec2 ovalStep(vec2 size) {
    vec2 aside = (2.0 * fragTexCoord - 1.0) * size / length(size);
    return squeeze * aside * sqrt(0.38);
}

// A point of the disc with six more on every ring. The rim of the disc has the length one.
vec2 ringPoint(int ring, int i, int rings) {
    float angle = 6.2831853 * (float(i) + 0.5 * float(ring & 1)) / float(6 * ring);
    return vec2(cos(angle), sin(angle)) * float(ring) / float(rings);
}

vec4 layerAt(vec2 offset, vec2 oval, vec2 size) {
    offset -= oval * dot(offset, oval);
    return textureLod(layer, renderUV(fragTexCoord + offset / size), 0.0);
}
