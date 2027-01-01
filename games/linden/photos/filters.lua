-- Looks for a finished photo. native/photo/develop.hpp explains every number. "from" is the side of the light in
-- degrees, zero is above and 90 is right. "file" ends the name of the saved version.
local films = {
    {name = "Sommerrolle", file = "sommerrolle", gain = {1.16, 1.03, 0.84}, gel = {1, 0.985, 0.93},
     shadows = {0.012, 0.004, -0.010}, lights = {0.018, 0.006, -0.022}, saturation = 0.06, contrast = 0.10,
     fade = 0.022, glow = 0.10, threshold = 0.72, bloom = {1, 0.72, 0.5}},
    {name = "Fördeblau", file = "foerdeblau", gain = {0.90, 1.02, 1.12}, gel = {0.965, 0.99, 1},
     shadows = {-0.018, 0.008, 0.026}, lights = {0.006, 0.006, -0.004}, saturation = -0.10, contrast = 0.12,
     fade = 0.026},
    {name = "Leuchttisch", file = "leuchttisch", exposure = -0.12, gain = {1.02, 1, 1.02},
     shadows = {-0.006, -0.004, 0.012}, lights = {0.010, 0.002, -0.006}, saturation = 0.30, contrast = 0.48},
    {name = "Dachboden", file = "dachboden", exposure = 0.12, gain = {1.10, 1, 0.90}, gel = {1, 0.97, 0.88},
     shadows = {0.030, 0.006, 0.020}, lights = {0.014, 0.008, -0.030}, saturation = -0.34, contrast = -0.18,
     fade = 0.075, haze = 0.02, air = {1, 0.86, 0.68}},
    {name = "Hafengrau", file = "hafengrau", mono = 1, weights = {0.30, 0.56, 0.14}, exposure = 0.10,
     shadows = {0.004, 0, -0.004}, lights = {0.006, 0.002, -0.006}, contrast = 0.20, fade = 0.03,
     glow = 0.10, threshold = 0.7},
    {name = "Tusche", file = "tusche", mono = 1, weights = {0.46, 0.44, 0.10}, exposure = -0.05, contrast = 0.72},
}

local moods = {
    {name = "Goldene Stunde", file = "goldene-stunde", from = -60, exposure = -0.10, gain = {1.28, 0.97, 0.72},
     gel = {1, 0.90, 0.76}, shadows = {0.002, -0.014, 0.030}, lights = {0.040, -0.002, -0.030},
     saturation = 0.04, contrast = 0.12, glow = 0.35, threshold = 0.62, bloom = {1, 0.74, 0.42},
     lamp = 0.85, sun = {1, 0.56, 0.24}, shade = 0.34},
    {name = "Blaue Stunde", file = "blaue-stunde", exposure = -0.48, gain = {0.84, 0.92, 1.34},
     gel = {0.72, 0.84, 1}, shadows = {-0.016, -0.004, 0.040}, lights = {0.044, 0.002, -0.020},
     saturation = -0.22, contrast = 0.10, glow = 0.40, threshold = 0.66, bloom = {1, 0.74, 0.50},
     haze = 0.03, air = {0.20, 0.34, 0.72}},
    {name = "Mittagslicht", file = "mittagslicht", from = 0, exposure = 0.16, gain = {1.05, 1.01, 0.95},
     shadows = {-0.008, 0, 0.014}, lights = {0.010, 0.006, -0.012}, saturation = 0.14, contrast = 0.30,
     glow = 0.12, threshold = 0.8, lamp = 0.35, sun = {1, 0.95, 0.82}},
    {name = "Gewitter", file = "gewitter", from = 35, exposure = -0.50, gain = {0.95, 1.01, 1.06},
     gel = {0.66, 0.73, 0.76}, shadows = {-0.014, 0.004, 0.016}, lights = {-0.008, 0.008, 0.002},
     saturation = -0.42, contrast = 0.38, lamp = 0.50, sun = {0.88, 0.95, 1}, shade = 0.45},
    {name = "Mondnacht", file = "mondnacht", from = 30, exposure = -1.25, gain = {0.82, 0.96, 1.28},
     gel = {0.40, 0.53, 0.74}, shadows = {-0.010, 0, 0.026}, lights = {-0.010, 0.006, 0.016},
     saturation = -0.46, contrast = 0.20, glow = 0.45, threshold = 0.68, bloom = {0.70, 0.84, 1},
     lamp = 0.70, sun = {0.62, 0.80, 1}, shade = 0.45},
    {name = "Neonnacht", file = "neonnacht", from = -90, exposure = -0.85, gain = {0.98, 0.90, 1.24},
     gel = {0.90, 0.80, 1}, shadows = {-0.024, 0.014, 0.050}, lights = {0.040, -0.014, 0.022},
     saturation = -0.06, contrast = 0.22, glow = 0.60, threshold = 0.60, bloom = {1, 0.45, 0.85},
     lamp = 0.75, sun = {1, 0.34, 0.74}, shade = 0.40},
    {name = "Nebelmorgen", file = "nebelmorgen", from = 0, exposure = 0.10, gain = {0.97, 1, 1.05},
     shadows = {0, 0.004, 0.012}, lights = {0.012, 0.004, -0.008}, saturation = -0.30, contrast = 0.02,
     fade = 0.025, haze = 0.15, air = {0.62, 0.68, 0.72}, glow = 0.55, threshold = 0.5, bloom = {1, 0.96, 0.9},
     lamp = 0.30, sun = {1, 0.93, 0.82}},
    {name = "Kerzenlicht", file = "kerzenlicht", from = 150, exposure = -0.95, gain = {1.28, 0.94, 0.66},
     gel = {1, 0.78, 0.56}, shadows = {0.012, -0.004, -0.010}, lights = {0.030, -0.004, -0.024},
     saturation = -0.14, contrast = 0.10, glow = 0.40, threshold = 0.55, bloom = {1, 0.66, 0.32},
     lamp = 1, sun = {1, 0.56, 0.20}, shade = 0.62},
}

local Filters = {groups = {{name = "Filme"}, {name = "Lichtstimmungen"}}}

-- One list for the arrow keys and the sheet of samples. Each group knows where its part begins.
for i, looks in ipairs({films, moods}) do
    Filters.groups[i].first = #Filters
    Filters.groups[i].count = #looks
    for _, look in ipairs(looks) do
        look.group = i
        Filters[#Filters + 1] = look
    end
end

return Filters
