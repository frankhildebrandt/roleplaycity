local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")

-- One full-resolution target per spatial sample. Temporal jitter would mix adjacent rays.
return function(settings, sampling)
    local values = Options.read(Options.pack(settings.values))
    Presets.apply(values, 4)
    values.antialias, values.scale, values.textures = sampling and 1 or 4, 3, 5
    values.moods = 2
    local graphics = Options.graphics(values)
    graphics.motion = 0
    return graphics
end
