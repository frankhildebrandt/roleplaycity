local Headwear = require("games.linden.character.accessories.headwear")
local Catalog = require("games.linden.character.hair_catalog")
local Wind = require("games.linden.environment.wind")
local Hair = {}
local abs, cos, sin, min, max = math.abs, math.cos, math.sin, math.min, math.max
local pi = math.pi

-- Long loose lengths, plaits and gathered tails carry different mass below their pivot.
function Hair.flex(look)
    if Headwear.lengths(look) then return 0.26 end
    if Headwear.tucksHair(look) then return 0 end
    local cut = Catalog.cuts[look.hair]
    local length, style, name = cut[2], cut[3], cut[4]
    if length == 1 or name == "crown" or name == "afro" or (length == 2 and style == 5) then return 0 end
    if length == 2 then return style == 4 and 0.24 or 0.38 end
    if style == 4 then return name == "sidebraid" and 0.34 or 0.67 end
    if style == 5 and name ~= "halfbun" then return 1.15 end
    return style == 3 and 0.85 or 1
end

-- Angles are bounded even after a teleport or a sudden 180 degree turn.
local function bound(value, limit)
    return max(-limit, min(limit, value))
end

-- Analytic underdamped motion about a constant target. The tip follows the upper segment.
local function swing(angle, velocity, target, frequency, dt)
    local x, d = angle - target, frequency * 0.63
    local w = frequency * 0.776595
    local s, c, decay = sin(w*dt)/w, cos(w*dt), math.exp(-d*dt)
    local offset = (velocity + d*x) * s + x*c
    return target + offset*decay, (velocity*c - (velocity*d + x*frequency^2)*s)*decay
end

-- Sample forces once per animation update, independently of shadow and reflection passes.
function Hair.forces(motion, player, world, time)
    if motion.flex == 0 then return end
    local speed = player.speed or 0
    local last, delta = motion.lastSpeed, time - (motion.lastHairTime or time)
    if last and delta > 0 and delta < 0.25 then
        motion.liftSpeed = motion.liftSpeed - bound(speed-last, 5) * 0.34 * motion.flex
    end
    motion.lastSpeed, motion.lastHairTime = speed, time
    motion.breeze = Wind.exposure(motion, world, player, time)
end

function Hair.step(motion, yaw, dt, phase)
    local flex = motion.flex or 1
    if flex == 0 then return end
    local turn = (yaw - (motion.hairYaw or yaw) + pi) % (2 * pi) - pi
    local move, run, air = motion.gait.move, motion.gait.run, motion.breeze or 0
    local breeze = 0.96*cos(yaw) + 0.28*sin(yaw)
    local reach = 0.10 + 0.14*run
    local rate = dt <= 0.25 and bound(turn/max(dt,0.001), 4) or 0
    local sweep = (-0.085*rate + reach*move*sin(phase) - 0.31*air*breeze) * flex
    local bounce = (-reach*move + 0.11*move*cos(2*phase) - 0.16*air*(1-0.8*abs(breeze))) * flex
    local stiffness = 22 - 7*flex
    motion.roll, motion.rollSpeed = swing(motion.roll, motion.rollSpeed, bound(sweep,.49), stiffness, dt)
    motion.tip, motion.tipSpeed = swing(motion.tip, motion.tipSpeed, motion.roll, 0.82*stiffness, dt)
    motion.lift, motion.liftSpeed = swing(motion.lift, motion.liftSpeed, bounce, stiffness, dt)
    motion.hairYaw = yaw
    local root, ends = bound(motion.lift,.42), motion.lift * 0.38
    if motion.collar then
        local angle = motion.collar + 0.06 * move
        root = min(0, root) - angle - 1.2*max(0,motion.face.pitch) - 0.16*abs(motion.face.yaw)
        ends = ends + angle*(motion.body == 1 and 0.55 or 0.78)
    end
    motion.pose:rotate("hair", root, 0, bound(motion.roll, 0.52))
    motion.pose:rotate("ends", bound(ends, .68), 0, bound(motion.tip * 0.80, .44))
end

return Hair
