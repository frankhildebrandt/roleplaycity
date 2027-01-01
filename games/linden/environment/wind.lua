local Rain = require("games.linden.scenery.rain")
local Cells = require("games.linden.environment.cells")
-- The direction in which the wind, the swell and the weather move.
local Wind = {x = -0.96, z = 0.28}

-- The canopy shader samples the same travelling front in island metres and weather seconds.
function Wind.speed(x, z, t, weather)
    local wave = 0.044*x - 0.013*z + 1.49*t
    local gust = 0.65 + 0.22*math.sin(wave) + 0.13*math.sin(wave*1.73 - t*0.8)
    return gust * (0.32 + 0.25*weather[1] + 0.43*weather[2] + 0.55*(weather[5] or 0))
end

-- Tell whether nothing covers somebody of this height.
function Wind.open(world, x, z, height)
    return Rain.surface(world, x, z) < world:height(x, z) + height
end

-- Tell whether wind and rain reach a figure. Cache shelter between steps. Walking through a doorway must
-- update it promptly.
function Wind.reaches(motion, world, player, time)
    if player.state.car or player.state.bed then return false end
    local x, z = player.x, player.z
    if not motion.check or time < motion.check or time - motion.check > 0.4
        or (x - motion.checkX)^2 + (z - motion.checkZ)^2 > 0.6^2 then
        motion.openAir = Wind.open(world, x, z, motion.height)
        motion.check, motion.checkX, motion.checkZ = time, x, z
    end
    return motion.openAir
end

function Wind.exposure(motion, world, player, time)
    local climate = world and world.environment
    if not climate or not climate.weather or not Wind.reaches(motion, world, player, time) then return 0 end
    return Wind.speed(player.x, player.z, climate.seconds or time, Cells.at(climate, player.x, player.z))
end

return Wind
