local Water = require("games.linden.island.water")
local waves = require("games.linden.diving.waves")
local Look = require("games.linden.environment.look")
local View = {}
local min, max = math.min, math.max

-- Limit the orbit before the usual obstruction test. A low camera stays above breaking water,
-- a submerged one stays between the bed and the underside of the surface.
local function orbit(anchor, world, target, eye)
    local level = Water.surface(eye.x, eye.z)
    local y = anchor.ground + anchor.height
    if anchor.submerged then
        target.y = min(y + 0.19, level - 0.16)
        local surface = level + min(0, waves(eye.x, eye.z, world.environment))
        eye.y = min(surface - 0.19, max(world:height(eye.x,eye.z) + 0.34, eye.y + 0.57))
    else
        local crest = level + waves(eye.x, eye.z, world.environment)
        target.y = max(y - 0.07, anchor.waterY + 0.07)
        eye.y = max(crest + 0.34, eye.y + 0.21)
    end
end

function View.anchor(camera, motion, player)
    local depth = motion.depth
    local level = Water.surface(motion.x, motion.z)
    local anchor = {x = motion.x, z = motion.z, ground = motion.ground, height = motion.eyeY,
        waterY = motion.waterY, orbit = orbit}
    if depth >= 0.26 then
        camera.submerged, anchor.submerged = depth, true
        -- Negative sight selects the water medium in air.glsl, in metres to full extinction.
        camera.sight = -((player.state.tank and 23 or 10) - depth*0.25)
        anchor.ground = min(anchor.ground, level - 0.18 - motion.eyeY)
    else
        anchor.ground = max(anchor.ground, motion.waterY + 0.12 - motion.eyeY)
    end
    if camera.first then anchor.x, anchor.z = motion.eyeX, motion.eyeZ end
    return anchor
end

-- The regulator light follows the diver, so the seabed stays legible at night. Drifting particles scatter a little
-- of it around the hands. The cone starts before the outstretched arms, which would hide it.
function View.lamp(renderer, player, climate)
    local state = player.state
    if not state.tank then return end
    local y = Water.surface(player.x, player.z) - state.depth
    local dx, dz = -math.sin(player.yaw), -math.cos(player.yaw)
    local power = 0.28 + 1.65*climate.lamps + 0.06*state.depth
    renderer:beam(player.x, y, player.z, dx, -0.19, dz, 13, 0.88, 0xcaffed, 0.68*power, 0.015)
    renderer:movingLight(player.x+dx*1.6, y+0.12, player.z+dz*1.6, 5, 0xd8fff5, 0.62*power)
    renderer:spotLight(player.x+dx*1.2, y, player.z+dz*1.2, dx, -0.19, dz, 17, 0.7, 0xd8fff5, 2.2*power)
end

function View.look(climate, x, z, camera)
    local look = Look.at(climate, x, z)
    if camera and camera.submerged then
        local shade = min(1, camera.submerged/10)
        look.shadows = {-0.007,0.009,0.017}
        look.lights = {-0.04-0.04*shade,0.02,0.03}
        look.exposure = look.exposure - 0.16*shade
    end
    return look
end

return View
