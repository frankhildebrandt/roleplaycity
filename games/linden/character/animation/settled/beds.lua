local Fit = require("games.linden.character.animation.settled.fit")
local asin, cos, pi, sin = math.asin, math.cos, math.pi, math.sin

-- Every way of lying by its number in postures/catalog.lua, written like the poses in seats.lua. Heights count from the
-- mattress. The body starts on its back, "roll" turns it over, and "level" flattens the incline of the bed.
local Beds = {}

-- Place a leg from the hip of a body that has moved by "hips" and turned by "roll": "flex" bends the hip, "bend" the
-- knee, "point" stretches the foot. The ankle comes to rest at "height".
local function leg(fit, side, hips, roll, flex, bend, point, height, out)
    local c, s = cos(roll), sin(roll)
    local calf = flex - bend
    local front = fit.upper * sin(flex) + fit.lower * sin(calf)
    local along = fit.upper * cos(flex) + fit.lower * cos(calf)
    local across = fit.out + (out or 0)
    local toe, rise = cos(calf) * cos(point) + sin(calf) * sin(point), sin(calf) * cos(point) - cos(calf) * sin(point)
    local sole, heel = sin(calf) * cos(point) - cos(calf) * sin(point), -cos(calf) * cos(point) - sin(calf) * sin(point)
    return {
        x = side * (hips[1] + side * across * c - front * s), y = height, z = fit.hip.z + hips[3] - along,
        aim = {-side * s * toe, c * toe, rise}, face = {-side * s * sole, c * sole, heel}, bend = {-side * s, c, 0},
    }
end

-- Clasp the hands behind the head.
Beds[33] = function(fit)
    local function hand(y, z)
        return {joint = "head", mirror = "head", x = 0.075, y = y, z = z, aim = {-1, 0.45, 0.1}, face = {0.1, 0.1, -1},
                bend = {1, 0.25, -0.15}, raise = 0.20, shape = "soft"}
    end
    return {
        neck_01 = {-0.10, 0, 0}, head = {-0.10, 0, 0}, hands = {l = hand(0.045, 0.125), r = hand(0.065, 0.150)},
        legs = {leg(fit, -1, {0, 0, 0}, 0, 0.02, 0.05, 0.55, 0.075, 0.03), leg(fit, 1, {0, 0, 0}, 0, 0.06, 0.12, 0.55, 0.075, 0.05)},
    }
end

-- Lie on the left side with bent knees and the head on the pillow, one hand below the cheek and the other in front of the chest.
local function side(fit, hips, flex, bend)
    local shoulder, tilt = fit.hip.z + hips[3] + fit.shoulder, (0.125 - fit.cushion) / 0.37
    return {
        level = 1, hips = hips, pelvis = {0, 0, pi / 2}, neck_01 = {-0.10, 0, tilt}, head = {-0.06, 0, tilt}, legs = {
            leg(fit, -1, hips, pi / 2, flex, bend, 0.7, 0.055), leg(fit, 1, hips, pi / 2, flex + 0.16, bend + 0.10, 0.7, 0.145),
        },
        hands = {
            l = {joint = "head", mirror = "head", x = 0.088, y = -0.045, z = -0.035, aim = {0, 0.9, -0.25}, face = {-1, 0, 0},
                 bend = {0.9, -0.1, -0.7}, forward = 0.2, shape = "soft"},
            r = {x = hips[1] - 0.34, y = 0.06, z = shoulder - 0.16, aim = {-0.5, -0.05, 1}, face = {0.1, -1, 0}, bend = {-0.3, 0.5, -1},
                 forward = 0.2, shape = "soft"},
        },
    }
end

Beds[34] = function(fit)
    local plan = fit.skirted and side(fit, {0.06, 0.075, 0}, 0.25, 0.55) or side(fit, {0.10, 0.075, 0}, 0.55, 1.0)
    plan.spine_01, plan.spine_03 = {-0.10, 0, 0}, {-0.08, 0, 0}
    return plan
end

Beds[35] = function(fit)
    return Fit.mirror(Beds[34](fit))
end

-- Lie on the front with the head turned to the left and the arms around the pillow. The back arches up to its height.
Beds[36] = function(fit)
    local hips, head, lift = {0, 0, 0}, fit.hip.z + fit.head, 0.55 * fit.cushion
    local function hand(x, z)
        return {x = x, y = 0.06, z = head + z, aim = {0.55, 0, 1}, face = {0, -1, 0}, bend = {-1, 0.05, -0.3},
                raise = 0.12, shape = "soft"}
    end
    return {
        level = 1, hips = hips, pelvis = {0, 0, pi}, spine_01 = {lift, 0, 0}, spine_03 = {lift, 0, 0},
        neck_01 = {lift, 0.55, 0}, head = {lift, 0.55, 0}, legs = {
            leg(fit, -1, hips, pi, 0, 0.10, 1.05, 0.115, 0.04), leg(fit, 1, hips, pi, 0, 0.16, 1.05, 0.125, 0.07),
        },
        -- The body has turned over, so its right arm lies on the left.
        hands = {l = hand(-0.26, 0.02), r = hand(-0.30, 0.05)},
    }
end

-- Draw the knees up and round the back.
Beds[37] = function(fit)
    local plan = side(fit, {0.24, 0.075, 0.04}, 1.35, 2.0)
    plan.spine_01, plan.spine_03 = {-0.32, 0, 0}, {-0.30, 0, 0}
    plan.neck_01[1], plan.head[1] = -0.22, -0.16
    return plan
end

-- Prop the trunk on the left elbow with the cheek in the hand. The elbow rests on the pillow, which lifts the trunk.
Beds[38] = function(fit)
    local plan = fit.skirted and side(fit, {0.06, 0.075, 0}, 0.20, 0.45) or side(fit, {0.08, 0.075, 0}, 0.40, 0.75)
    local lean = 0.115 + fit.cushion
    plan.spine_01, plan.spine_03, plan.neck_01, plan.head = {-0.06, 0, -lean}, {-0.05, 0, -lean}, {0, 0, 0}, {0, 0, 0.10}
    plan.hands.l = {joint = "head", mirror = "head", x = 0.085, y = -0.01, z = -0.015, aim = {-0.1, 1, 0.25}, face = {-1, 0, 0},
                    bend = {0, -0.6, 1}, raise = 0.15, shape = "soft"}
    plan.hands.r = {x = -0.24, y = 0.06, z = fit.hip.z + 0.22, aim = {-0.6, -0.05, 0.8}, face = {0.1, -1, 0}, bend = {0.4, 0.6, -0.5},
                    shape = "soft"}
    return plan
end

-- Sit up against the headboard with stretched legs. A thick pillow fills the gap behind a back that leans further.
Beds[39] = function(fit)
    local gap = 0.42
    local hips, lean = {0, 0, fit.board - gap}, asin((gap - 0.09) / fit.shoulder)
    return {
        level = 1, hips = hips, pelvis = {lean - pi / 2, 0, 0}, spine_01 = {-0.08, 0, 0}, spine_03 = {-0.06, 0, 0},
        neck_01 = {-0.3 * lean, 0, 0}, head = {-0.05 - 0.3 * lean, 0, 0},
        legs = {leg(fit, -1, hips, 0, 0.04, 0.10, 0.5, 0.075, 0.03), leg(fit, 1, hips, 0, 0.10, 0.18, 0.5, 0.075, 0.05)},
        hands = {l = fit:lap(0.18, 0.5), r = fit:lap(0.22, 0.45)},
    }
end

-- Set up the right leg and rest the hands on the belly.
Beds[40] = function(fit)
    local function hand(x, y)
        return {joint = "spine_01", mirror = "spine_01", x = x, y = y, z = -0.17 - fit.belly, aim = {-1, 0.1, 0.05}, face = {0, 0, 1},
                bend = {1, -0.4, 0.5}, shape = "soft"}
    end
    return {
        legs = {leg(fit, -1, {0, 0, 0}, 0, 0.02, 0.05, 0.55, 0.075, 0.03),
                fit:stand(fit.out + 0.02, fit.hip.z - 0.42 * fit.size, 0.1, 0, {0.05, 1, 0})},
        hands = {l = hand(0.06, 0.02), r = hand(0.08, 0.06)},
    }
end

return Beds
