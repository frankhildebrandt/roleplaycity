-- Geometry extends past the last clear pixel to cover the camera boom and cell hysteresis.
-- Only the nearby tiles carry interiors. Distant landscape uses the same world data.
return {
    {reach = 2200, haze = 2080},
    {reach = 3300, haze = 3140},
    {reach = 4300, haze = 4090, extension = 160, scale = 0.35},
    {reach = 7250, haze = 7000, extension = 240, scale = 0.55},
    {reach = 12300, haze = 12000, extension = 320, scale = 0.75},
}
