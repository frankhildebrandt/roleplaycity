local Hands = require("games.linden.character.animation.hands")
local Pose = require("games.linden.character.interactions.pose")
local Prop = require("games.linden.partners.prop")
local steps = require("games.linden.partners.pose.steps")
local sin, cos, pi, max = math.sin, math.cos, math.pi, math.max
local pulse = Pose.pulse
local clasp = {0.56, 0.73, 0.78, 0.81, -0.05, 0.18, 0.32, -0.22, 0.54}

-- Measure the higher shoulder as well as the average. A low grip can be beyond the taller arm's reach.
local function middle(a, b)
    local high = max(a.shoulder, b.shoulder)
    return {x = (a.m.x + b.m.x)/2, z = (a.m.z + b.m.z)/2,
            y = max(high - 0.302, (a.shoulder+b.shoulder)/2 - 0.208)}
end

local function meet(a, b, t, duration, gap, give)
    local distance = max(0, (gap-0.734)/2)
    local function bow(f, other)
        local amount = pulse(t, 0.16, 0.81, duration-0.85, duration-0.2)
        local look = give and -0.64*pulse(t, 0.17, 0.72, 1.87, 2.37) or -0.17*pulse(t, 0.49, 0.81, 0.88, 1.17)
        local height = other.eye-f.eye
        steps(f, t, duration, distance, amount*(0.006+0.052*max(0, -height)))
        f:lean(amount, -0.083*amount, 0.092*amount, 0, look+height*0.87+0.06)
    end
    bow(a, b)
    bow(b, a)
    return middle(a, b)
end

local function shake(a, b, t, duration, gap)
    local center = meet(a, b, t, duration, gap)
    local pressure = pulse(t, 0.65, 0.84, 1.79, 1.99)
    local lift = pulse(t, 0.09, 0.65, 1.90, 2.32)
    center.y = center.y + 0.058*pressure*sin((t-0.71)*11.5)*(1.32-0.3*t)
    local shape = {unpack(Hands.soft)}
    Hands.mix(shape, clasp, pressure)
    local function grip(f)
        f:reach(f.m.arms.right, f:offset(center, 0.017, 0, 0.045), {
            fingers = f:direction(-0.13, 0.10, 1), palm = f:direction(-1, 0, 0),
            elbow = {0.64, -1, -0.44}, forward = 0.23,
        }, shape, lift)
    end
    grip(a)
    grip(b)
end

-- Keep opposite hands in contact on a gently rising diagonal as the pair steps together.
local function dance(a, b, t, duration, gap)
    local lift = pulse(t, 0.12, 0.82, 8.07, 8.79)
    local beat = (t-0.85)*pi/0.9
    local sway = sin(beat/2)*lift
    local difference = Pose.ease(math.abs(a.eye-b.eye), 0.03, 0.50)
    local short = 1-Pose.ease(math.min(a.m.height, b.m.height), 1.44, 1.68)
    local function rock(f, other, sign)
        steps(f, t, duration, max(0, (gap-0.744+0.05*difference+0.038*short)/2), lift*(0.013 + 0.010*cos(2*beat)), sign)
        f:lean(lift, -0.029*lift, 0.118*sway, sign*0.072*sway, (other.eye-f.eye)*0.94, -0.12*sway)
    end
    rock(a, b, 1)
    rock(b, a, -1)
    local center = middle(a, b)
    for sign = -1, 1, 2 do
        local up = 0.062 + sign*(0.061 + 0.051*sway) + 0.024*sin(beat)*lift
        local spread = 1 - 0.68*difference
        local target = a:offset(center, (0.32 - 0.04*difference - 0.016*short)*sign, up*spread, 0.049*sign*sway*spread)
        local function grip(f, side, top)
            local arm = side > 0 and f.m.arms.right or f.m.arms.left
            f:reach(arm, f:offset(target, 0, top*0.017, 0.043), {
                fingers = f:direction(0.07*side, -top*0.12, 1), palm = f:direction(-side*0.12, -top, 0),
                elbow = {0.65, -1, -0.36}, forward = 0.16,
            }, Hands.grip, lift)
        end
        grip(a, sign, sign)
        grip(b, -sign, -sign)
    end
end

-- The giver draws from the hip first. Neither hand moves away until the server confirms the change.
local function pass(a, b, t, duration, gap, p)
    local center = meet(a, b, t, duration, gap, true)
    local prop = Prop.new(p.action)
    local function offer(f, time)
        local lift = pulse(time, 0.08, 0.42, 1.82, 2.37)
        local reach = pulse(time, 0.43, 1.09, 1.72, 2.04)
        local pocket = f:offset(f.chest, 0.26+0.32*f.m.clearance, -0.19, 0.145)
        local function mix(x,y) return x+(y-x)*reach end
        local at = {x = mix(pocket.x, center.x), y = mix(pocket.y, center.y) + 0.06*sin(reach*pi),
                    z = mix(pocket.z, center.z)}
        f:reach(f.m.arms.right, f:offset(at, prop.side, -prop.under, prop.front), {
            fingers = f:direction(-0.11, 0.02, 1), palm = f:direction(-1, prop.under > 0 and 4 or 0, 0),
            elbow = {0.66, -1, -0.52}, forward = 0.24*reach,
        }, prop.under > 0 and Hands.soft or clasp, lift)
    end
    offer(a, t)
    offer(b, duration-t)
    if t >= 0.4 and t <= duration-0.4 then
        local owner = p.passed and b or a
        prop:hold(owner, a.m.yaw)
        owner.avatar.held = prop
    end
end

return function(a, b, t, duration, gap, p)
    if p.action == "shake" then return shake(a, b, t, duration, gap) end
    if p.action == "dance" then return dance(a, b, t, duration, gap) end
    pass(a, b, t, duration, gap, p)
end
