-- The characters of light. Every morning, noon, evening and night gets a mixture of two of them, see mood.lua.
-- "haze" is dust and moisture in the air: below zero it is clear after rain, towards one it is milky and warm.
-- "glow" is the light around the low sun, "after" the light that high clouds and the sky opposite still receive.
-- "veil" is the cover of high clouds, "ripples" their share of small flakes instead of long streaks.
-- "look" shifts the finished picture like the entries in look.lua. Every entry needs all values.
return {
    -- After a cold front: a small sharp sun, a thin yellow edge and a pink belt opposite.
    {name = "klar", haze = -0.40, glow = {0.52, 0.22, 0.02}, after = {0.24, 0.10, 0.17}, veil = 0.12, ripples = 0.2,
     look = {shadows = {-0.008, 0, 0.012}, lights = {0, 0, 0.004}, saturation = 0.03, contrast = 0.05}},
    -- Dust from the fields: the sun is large and soft, and everything takes its colour.
    {name = "gold", haze = 0.60, glow = {0.82, 0.36, 0.03}, after = {0.26, 0.13, 0.05}, veil = 0.28, ripples = 0.3,
     look = {shadows = {0.006, 0.002, -0.006}, lights = {0.018, 0.008, -0.020}, saturation = 0.02, contrast = -0.02}},
    -- High flakes catch fire from below, long after the streets lie in the shade.
    {name = "glut", haze = 0.20, glow = {0.90, 0.19, 0.02}, after = {0.70, 0.16, 0.07}, veil = 0.85, ripples = 0.9,
     look = {shadows = {0.004, -0.006, 0.006}, lights = {0.020, -0.002, -0.014}, saturation = 0.06, contrast = 0.03}},
    -- Fine dust far above scatters red into the blue of the upper air.
    {name = "violett", haze = 0.08, glow = {0.72, 0.22, 0.07}, after = {0.34, 0.11, 0.26}, veil = 0.46, ripples = 0.3,
     look = {shadows = {0.004, -0.006, 0.014}, lights = {0.010, -0.004, 0.008}, saturation = 0.03, contrast = 0}},
    -- Damp warm air turns all colours into chalk.
    {name = "pastell", haze = 0.75, glow = {0.46, 0.24, 0.15}, after = {0.36, 0.17, 0.20}, veil = 0.42, ripples = 0.1,
     look = {shadows = {0.008, 0.004, 0.008}, lights = {0.006, 0, 0.002}, saturation = -0.06, contrast = -0.06}},
    -- A dense veil ahead of the next weather: hardly any colour, a silver day and a pale strip in the evening.
    {name = "silber", haze = 0.35, glow = {0.34, 0.20, 0.09}, after = {0.09, 0.07, 0.09}, veil = 0.88, ripples = 0,
     look = {shadows = {-0.002, 0.002, 0.006}, lights = {-0.008, 0, 0.006}, saturation = -0.08, contrast = -0.02}},
}
