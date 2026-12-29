local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")

-- Match the vertical angle of the framed preview without changing the saved camera.
return function(settings, aspect, offscreen)
    local values = Options.read(Options.pack(settings.values))
    Presets.apply(values, 4)
    values.antialias, values.scale, values.textures = 4, offscreen and 4 or 3, 5
    local graphics = Options.graphics(values)
    graphics.motion = 0
    if offscreen and aspect < 16/9 then
        graphics.fov = math.deg(2 * math.atan(math.tan(math.rad(graphics.fov)/2)*aspect*9/16))
    end
    return graphics
end
