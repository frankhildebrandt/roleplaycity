local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Style = setmetatable({fov = 29}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
local camera = {
    eye = {x = 41.85, y = 0.96, z = -7.88},
    target = {x = 41.85, y = 0.91, z = -2.4}, yaw = math.pi,
}

-- Use neighbouring seats and keep the standing pair on the same row of paving stones.
local function stage(body, outfit)
    local actors = {}
    local function person(x, z, cut)
        local id = #actors + 1
        local p = Game.spawn(id, "Gast " .. id)
        p.x, p.z, p.yaw, p.state.look = x, z, 0.84, outfit(body, cut, 47)
        assert(not world:blocked(p.x, p.z, Game.radius))
        actors[id] = p
        return p
    end
    for i, cut in ipairs({29, 1}) do
        local p = person(41.5+i, -3.1, cut)
        assert(Game.action(world, p, actors, "use") and p.state.sitting)
    end
    person(41.00, -2.52, 1)
    person(40.10, -2.52, 29)
    return actors
end

local function pelvis(avatar)
    local pose, motion = avatar.pose, avatar.motion
    local _, y = pose:point("pelvis", pose:pivot("pelvis"))
    return motion.ground + motion.offset + y * motion.scale
end

return function(outfit)
    world.environment = Game.environment.preview(14)
    local scene = Scene.new(world, Style, require("engine.client.fonts").new())
    for body = 1, 2 do
        local actors = stage(body, outfit)
        scene:update(actors[1], actors, 10, true)
        scene:render(actors[1], actors, camera, 10)
        assert(window.screenshot("build/brunnenplatz-" .. body .. ".png"))
        window.finish()
        local visitors = scene.avatars
        assert(math.abs(pelvis(visitors[1]) - pelvis(visitors[2])) < 0.0001)
        assert(visitors[1].motion.eyeY == visitors[2].motion.eyeY)
        local gain = visitors[4].motion.eyeY - visitors[3].motion.eyeY
        print(("rig %d  bench pelvis %.1f mm  standing camera gain %+.1f mm"):format(
            body, 1000*pelvis(visitors[1]), 1000*gain))
    end
end
