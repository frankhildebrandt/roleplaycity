-- Garage order. Each strut has a spring (N/m), damper (N s/m), effective load
-- transfer height and travel from the laden ride height (all three in metres).
local function strut(rate, damping, lever, bump, droop)
    return {rate = rate, damping = damping, lever = lever, bump = bump, droop = droop}
end

return {
    strut(31000, 2950, 0.48, 0.038, 0.085),
    strut(32500, 3000, 0.46, 0.038, 0.078),
    strut(42500, 4450, 0.45, 0.038, 0.090),
    strut(40000, 4050, 0.51, 0.038, 0.095),
    strut(48000, 5100, 0.58, 0.052, 0.115),
    strut(47500, 4700, 0.65, 0.052, 0.125),
    strut(39500, 4150, 0.56, 0.052, 0.105),
    strut(135000, 14100, 0.96, 0.051, 0.135),
    strut(156000, 18100, 0.94, 0.051, 0.140),
    strut(47500, 3710, 0.40, 0.036, 0.063),
    strut(41300, 3720, 0.45, 0.039, 0.077),
    strut(31000, 1240, 0.42, 0.006, 0.008),
    strut(34000, 1250, 0.46, 0.006, 0.009),
    strut(21200, 1510, 0.43, 0.016, 0.024),
    strut(25400, 1960, 0.46, 0.019, 0.027),
    strut(62000, 5300, 0.36, 0.032, 0.055),
    strut(112000, 11600, 0.82, 0.050, 0.130),
    strut(56000, 5100, 0.40, 0.034, 0.062),
    strut(54000, 4650, 0.37, 0.033, 0.058),
    strut(70000, 5500, 0.34, 0.028, 0.048),
}
