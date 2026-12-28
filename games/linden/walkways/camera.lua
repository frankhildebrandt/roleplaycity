local Plan = require("games.linden.walkways.plan")
local ease = require("games.linden.character.interactions.pose").ease

-- Add only the change in framing. Keep any mouse input, including a look around while holding still.
return function(camera, state, motion)
    local site = Plan.sites[state.climb]
    if not site then
        camera.ladder = nil
        return
    end
    local path = camera.ladder
    if not path or path.site ~= site or path.first ~= camera.first then
        local side = camera.first and 0 or 0.48
        local pitch = camera.first and (state.lift > site.height/2 and 0.36 or -0.28) or 0.07
        path = {
            site = site, first = camera.first, t = 0, side = side, pitch = pitch,
            turn = (side - site.yaw - camera.yaw + math.pi) % (2*math.pi) - math.pi,
            tilt = pitch - camera.pitch,
        }
        camera.approach, camera.ladder = nil, path
    end
    local t = ease(motion.grip or state.grip, 0.09, 0.65)
    camera:look(path.turn*(t - path.t), path.tilt*(t - path.t), 0)
    if t == 1 then path.turn, path.tilt = path.side, path.pitch - 0.095 end
    path.t = t
end
