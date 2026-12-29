local Camera = require("engine.client.camera")
local View = require("games.linden.diving.view")
local Game = require("games.linden")
local Water = require("games.linden.island.water")
local sites = require("games.linden.places.dives")
local waves = require("games.linden.diving.waves")
local world = require("engine.world").new(Game.layout)
local camera = Camera.new()
local climate = {seconds = 15, weather = {1,1,0,1}}
world.environment = climate

-- The two perspectives must agree on the medium even at the pitch and zoom limits.
for _, site in ipairs(sites) do
    local x,z = site.dive.x, site.dive.z
    local level = Water.level(x,z)
    local surface = level + waves(x,z,climate)
    local motion = {x=x, z=z, eyeX=x, eyeZ=z, eyeY=1.6, waterY=surface}
    local player = {state = {}}
    for _, depth in ipairs({0, 0.42, site.dive.depth - 0.95}) do
        for _, first in ipairs({true,false}) do
            for _, pitch in ipairs({-0.4,0,0.72}) do
                camera.first, camera.pitch, camera.yaw = first,pitch,site.yaw
                camera.height, camera.sight, camera.submerged = motion.eyeY, nil, nil
                motion.depth, motion.ground = depth, (depth == 0 and surface+0.18 or level-depth) - motion.eyeY
                local anchor = View.anchor(camera, motion, player)
                camera:place(world, anchor)
                local eye = camera.eye
                assert(eye.y > world:height(eye.x, eye.z))
                if depth == 0 then
                    assert(not camera.submerged and not camera.sight)
                    assert(eye.y > level + waves(eye.x,eye.z,climate))
                else
                    assert(eye.y < level and camera.submerged == depth)
                    local free = camera.sight
                    player.state.tank = 0
                    View.anchor(camera, motion, player)
                    assert(free < 0 and camera.sight < free-10)
                    player.state.tank = nil
                end
            end
        end
    end
end
