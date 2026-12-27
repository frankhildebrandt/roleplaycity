local Rain = require("games.linden.scenery.rain")
local Wind = {}

-- The canopy shader samples the same travelling front in island metres and weather seconds.
function Wind.speed(x, z, t, weather)
    local wave = 0.044*x - 0.013*z + 1.49*t
    local gust = 0.65 + 0.22*math.sin(wave) + 0.13*math.sin(wave*1.73 - t*0.8)
    return gust * (0.32 + 0.25*weather[1] + 0.43*weather[2])
end

-- Cache shelter between steps. Walking through a doorway must update it promptly.
function Wind.exposure(motion, world, player, time)
    local climate = world and world.environment
    if not climate or not climate.weather or player.state.car or player.state.bed then return 0 end
    local x, z = player.x, player.z
    if not motion.check or time < motion.check or time - motion.check > 0.4
        or (x - motion.checkX)^2 + (z - motion.checkZ)^2 > 0.6^2 then
        local ground = world:height(x, z)
        motion.openAir = Rain.surface(world, x, z) < ground + motion.height
        motion.check, motion.checkX, motion.checkZ = time, x, z
    end
    return motion.openAir and Wind.speed(x, z, climate.seconds or time, climate.weather) or 0
end

return Wind
