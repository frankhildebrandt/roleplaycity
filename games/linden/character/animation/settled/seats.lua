local Fit = require("games.linden.character.animation.settled.fit")
local atan, cos, max, min, sin, sqrt = math.atan, math.cos, math.max, math.min, math.sin, math.sqrt

-- Every way of sitting by its number in postures/catalog.lua. A pose is built once for a seat and a body:
--   hips                          way of the root to the right, up and back
--   pelvis, spine_01, spine_03    turns on top of the ordinary animation as pitch, yaw and roll. A positive pitch leans
--   neck_01, head                 back, a positive yaw turns left
--   legs, hands                   goals of the left and the right limb, see goal.lua. A missing one stays as it is
--   lift                          share of a hand's breadth that held goods move up, clear of the legs
--   first                         the leg that has to be solved first, if the other one rests on it
-- Left limbs are written like right ones.
local Seats = {}

-- Lean against the backrest. The way the shoulders have to go decides the angle.
local function against(fit, slide, limit)
    if not fit.leans then return 0 end
    local height = min(fit.top - 0.06, 0.86) - fit.hip.y
    return min(limit, max(0, atan((fit.back - slide - 0.085) / height)))
end

local function plain(fit, out, back)
    return fit:stand(out or fit.hip.x + 0.054, back or fit.hip.z - fit.upper, 0.055, 0, {0.05, 0.6, -1})
end

-- Slide forward and stretch both legs. The thighs pass just above the front edge.
Seats[4] = function(fit)
    local slide = -max(0.08, 0.30 - fit.back)
    local lean = against(fit, slide, 0.62)
    local edge = max(0.10, fit.front + slide)
    local slope = min(0.34, max(0, fit.hip.y - fit.seat - 0.085) / edge)
    local knee = fit.hip.y - fit.upper * sin(slope)
    local function leg(out, pitch, share)
        local drop = knee - fit:ankle(pitch)
        local reach = fit.upper * cos(slope) + sqrt(max(0, (share * fit.lower)^2 - drop^2))
        return fit:stand(out, fit.hip.z + slide - reach, 0.24, pitch, {0.12, 1, -0.2})
    end
    local hand = fit.arm and fit:armrest() or fit:lap(0.20, 0.35)
    return {
        lift = 1, hips = {0, 0, slide}, pelvis = {lean, 0, 0}, spine_03 = {-0.14, 0, 0}, neck_01 = {-0.34 * lean, 0, 0},
        head = {-0.34 * lean, 0, 0}, legs = {leg(0.15, 0.55, 0.97), leg(0.19, 0.50, 0.93)}, hands = {l = hand, r = hand},
    }
end

-- Bend over the knees with the forearms on the thighs and the hands together in between.
Seats[5] = function(fit)
    local reach = fit.hip.z - fit.upper
    local function hand(x, y, z, aim)
        return {x = x, y = fit.hip.y + y, z = reach + z, aim = aim, face = {-1, -0.25, 0}, bend = {1, -0.15, 0.5},
                shape = "grip", forward = 0.10}
    end
    local function foot(back) return fit:stand(0.19, reach + back, 0.16, 0, {0.35, 0.6, -1}) end
    local left, right = hand(0.045, 0.085, -0.035, {-0.45, -0.45, -0.8}), hand(0.035, 0.06, -0.06, {-0.55, -0.35, -0.75})
    if fit.covered then left, right = fit:lap(0.36, 0.45), fit:lap(0.34, 0.45) end
    return {
        lift = 1.6, hips = {0, 0, -0.03}, pelvis = {-0.36, 0, 0}, spine_01 = {-0.30, 0, 0}, spine_03 = {-0.26, 0, 0},
        neck_01 = {0.22, 0, 0}, head = {0.36, 0, 0}, legs = {foot(0.05), foot(0.02)},
        hands = {l = left, r = right},
    }
end

Seats[6] = function(fit)
    local lean = against(fit, 0, 0.20)
    local spread = 0.62
    local function foot(extra)
        return fit:stand(fit.hip.x + fit.upper * sin(spread + extra) - 0.02, fit.hip.z - fit.upper * cos(spread + extra),
                         spread * 0.75, 0, {0.75, 0.7, -1})
    end
    return {
        pelvis = {lean, 0, 0}, spine_03 = {-0.4 * lean, 0, 0}, head = {-0.4 * lean, 0, 0},
        legs = {foot(0.05), foot(-0.05)}, hands = {l = fit:lap(0.27, 0.55), r = fit:lap(0.23, 0.45)},
    }
end

Seats[7] = function(fit)
    local reach, knee = fit.hip.z - fit.upper, {fit.covered and -0.05 or 0.45, 0.6, -1}
    return {
        legs = {fit:stand(-0.045, reach - 0.02, 0.10, 0, knee), fit:stand(-0.055, reach - 0.14, 0.20, 0.12, knee)},
        hands = {l = fit:lap(0.22, 0.35), r = fit:lap(0.26, 0.30)},
    }
end

-- Lay the right ankle on the left thigh, just above the knee.
Seats[8] = function(fit)
    local lean = against(fit, 0, 0.26)
    return {
        lift = 1, pelvis = {lean, 0, 0}, spine_01 = {-0.10, 0, 0}, spine_03 = {-0.4 * lean, 0, 0}, head = {-0.35 * lean, 0, 0},
        legs = {
            plain(fit, fit.hip.x + 0.02),
            {joint = "thigh_l", mirror = "thigh_r", x = -0.085, y = -0.80 * fit.upper, z = -0.118, aim = {0.10, -0.97, -0.2},
             face = {-1, -0.1, -0.1}, bend = {1, 0.45, -0.5}},
        },
        hands = {
            l = {joint = "calf_l", mirror = "calf_r", x = 0.075, y = -0.62 * fit.lower, z = 0.035, aim = {-0.38, 0.35, -1},
                 face = {-1, 0, 0}, bend = {1, -0.5, 0.3}, shape = "soft"},
            r = fit:knee(0.03),
        },
    }
end

-- Keep both knees together and set the feet to the left.
Seats[9] = function(fit)
    local back = fit.hip.z - 0.90 * fit.upper
    return {
        pelvis = {0, -0.10, 0}, spine_01 = {0, 0.06, 0}, spine_03 = {0, 0.06, 0},
        legs = {fit:stand(0.30 * fit.size, back, 0.30, 0, {-0.55, 0.6, -1}), fit:stand(-0.18 * fit.size, back - 0.03, -0.30, 0, {0.25, 0.6, -1})},
        hands = {l = fit:lap(0.30, 0.45), r = fit:lap(0.20, 0.55)},
    }
end

-- Stretch the left arm along the backrest and open the shoulders to that side.
Seats[10] = function(fit)
    local lean = against(fit, 0, 0.30)
    local plan = {
        pelvis = {lean, 0.06, 0}, spine_01 = {0, 0.08, 0.04}, spine_03 = {-0.25 * lean, 0.10, 0.05}, neck_01 = {-0.2 * lean, -0.1, -0.05},
        head = {-0.2 * lean, -0.1, -0.03},
        legs = {fit:stand(0.24, fit.hip.z - 0.94 * fit.upper, 0.30, 0, {0.5, 0.6, -1}), plain(fit)},
        hands = {
            l = {x = 0.16 + 0.47 * fit.size, y = fit.top + 0.035, z = fit.back + 0.03, aim = {0.95, -0.22, -0.20},
                 face = {-0.2, -1, 0}, bend = {0, 0.35, 1}, raise = 0.16, shape = "soft"},
            r = fit:lap(0.24, 0.4),
        },
    }
    return fit.flip and Fit.mirror(plan) or plan
end

-- Rest both lower legs on the seat, the right one in front.
Seats[11] = function(fit)
    local back = max(0, fit.back - 0.17)
    local hip, high = fit.hip.z + back, fit.seat + 0.062
    local function leg(z, y)
        return {x = -0.10 * fit.size, y = high + y, z = hip + z * fit.size, aim = {-0.64, -0.08, -0.76}, face = {-0.76, 0, 0.64},
                bend = {1, 0.12, -0.35}, toes = 0}
    end
    local knee = fit:knee(0)
    return {
        hips = {0, 0, back}, pelvis = {0.10, 0, 0}, spine_01 = {-0.14, 0, 0}, spine_03 = {-0.08, 0, 0}, head = {0.08, 0, 0},
        legs = {leg(-0.20, 0), leg(-0.33, 0.01)}, hands = {l = knee, r = knee},
    }
end

-- Draw the knees up to the chest and hold the shins.
Seats[12] = function(fit)
    local back = max(0, fit.back - 0.17)
    local hip = fit.hip.z + back
    local function foot(out, z) return fit:stand(out, hip + z * fit.size, 0.08, 0, {0.05, 1, -0.3}, fit.seat) end
    local function hand(x, y)
        return {x = x, y = fit.seat + y * fit.size, z = hip - 0.385 * fit.size, aim = {-1, -0.15, 0.10}, face = {0, -0.1, 1},
                bend = {1, -0.45, -0.15}, forward = 0.18, shape = "grip"}
    end
    return {
        hips = {0, 0, back}, pelvis = {0.32, 0, 0}, spine_01 = {-0.26, 0, 0}, spine_03 = {-0.20, 0, 0}, neck_01 = {-0.06, 0, 0},
        head = {0.14, 0, 0}, legs = {foot(0.09, -0.43), foot(0.10, -0.40)}, hands = {l = hand(0.055, 0.34), r = hand(0.045, 0.39)},
    }
end

-- Let the back round and the head sink, with the hands loose between the thighs.
Seats[13] = function(fit)
    local reach = fit.hip.z - fit.upper
    local function hand(x, z)
        return {x = x, y = fit.hip.y + 0.045, z = reach + z, aim = {-0.35, -0.75, -0.6}, face = {-0.7, 0, 0.6}, bend = {1, -0.3, 0.6},
                shape = "soft", forward = 0.06}
    end
    local left, right = hand(0.06, 0.14), hand(0.075, 0.11)
    if fit.covered then left, right = fit:lap(0.24, 0.5), fit:lap(0.22, 0.5) end
    return {
        hips = {0, 0, -0.05}, pelvis = {0.20, 0, 0}, spine_01 = {-0.34, 0, 0}, spine_03 = {-0.34, 0, 0}, neck_01 = {-0.20, 0, 0.03},
        head = {-0.22, 0, 0.05}, legs = {fit:stand(0.17, reach - 0.06, 0.18, 0, {0.3, 0.6, -1}), fit:stand(0.18, reach + 0.03, 0.14, 0, {0.3, 0.6, -1})},
        hands = {l = left, r = right},
    }
end

-- Sit on the front of the seat with the heels off the floor.
Seats[14] = function(fit)
    local slide = -min(0.17, max(0.07, fit.front - 0.17))
    local function foot(out, z) return fit:stand(out, fit.hip.z + slide - z * fit.size, 0.05, -0.55, {0.05, 0.7, -1}) end
    return {
        hips = {0, 0, slide}, pelvis = {-0.10, 0, 0}, spine_01 = {-0.05, 0, 0}, spine_03 = {0.04, 0, 0}, head = {0.08, 0, 0},
        legs = {foot(0.13, 0.27), foot(0.14, 0.22)}, hands = {l = fit:lap(0.31, 0.3), r = fit:lap(0.29, 0.3)},
    }
end

return Seats
