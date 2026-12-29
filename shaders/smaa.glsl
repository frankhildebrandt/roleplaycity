// Settings for the original SMAA of Jimenez et al. 2012. It counts rows from the top, just like the rendered
// textures of SDL GPU, so gl_FragCoord addresses them without a flip.
uniform vec4 metrics;  // one texel as a share of the picture, then the size of the picture
#define SMAA_RT_METRICS metrics
#define SMAA_GLSL_3
#define SMAA_PRESET_HIGH
#include "smaa/SMAA.hlsl"
