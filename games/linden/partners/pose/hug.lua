local Hands = require("games.linden.character.animation.hands")
local Pose = require("games.linden.character.interactions.pose")
local steps = require("games.linden.partners.pose.steps")
local max, min, sin = math.max, math.min, math.sin

-- Tip the heads past opposite shoulders. A taller partner bends their knees a little more.
local function lean(a, b, t, duration, distance, close)
    local height = a.eye - b.eye
    local bow = 0.149 + 0.15*max(0, height) + 0.32*(a.m.belly+b.m.belly)
    local dip = close*(0.006 + max(0, height)*0.104)
    steps(a, t, duration, distance, dip)
    a:lean(close, -bow*close, -0.07*close, -(0.168+0.29*b.m.belly)*close, -0.04-height*0.82, -0.39)
    a.neck, a.waist = a:joint("neck_01"), a:joint("pelvis")
end

-- Locate the back on the actual bent spine, below the shoulder even on the shorter figure.
local function back(b, height)
    local p, q = b.chest, height > b.chest.y and b.neck or b.waist
    local v = (height-p.y)/(q.y-p.y)
    return {x = p.x + (q.x-p.x)*v, y = height, z = p.z + (q.z-p.z)*v}
end

-- Pass right over left at equal height. With a large height difference the shorter partner
-- wraps both arms around the waist and the taller partner reaches over both shoulders.
local function embrace(a, b, arm, lift, wrap, close, squeeze)
    local sign = arm.sign
    local high = a.shoulder - b.shoulder
    local over = Pose.ease(math.abs(high), 0.035, 0.165)
    local level = (1-over)*sign + over*(high > 0 and 1 or -1)
    local under = high < 0 and over or 0
    local y = min(b.shoulder-0.056, a.shoulder-0.103+0.07*level+0.148*under)
    local width = 0.165 + 0.30*b.m.clearance + 0.01*under - 0.029*squeeze
    local around = a:offset(back(b, y), sign*width, 0, (0.103+0.07*b.m.clearance-0.019*under)*b.m.scale)
    local open = a:offset(a.chest, sign*(0.53 + b.m.clearance*0.12), 0.045 + level*0.09, 0.28)
    local function mix(x, y) return x + (y-x)*wrap end
    local at = {x = mix(open.x, around.x), y = mix(open.y, around.y), z = mix(open.z, around.z)}
    at = a:offset(at, 0.053*sign*sin(math.pi*wrap), 0, 0)
    a:reach(arm, at, {
        forward = 0.15 + (0.37+0.15*under+0.32*a.m.clearance)*close, raise = 0.09*level - max(0, high)*0.43,
        fingers = a:direction(-sign*(0.88-0.37*under)*wrap, 0.05*level-max(0, high), 1-(0.42-0.41*a.m.clearance)*wrap),
        palm = a:direction(-sign*(1-wrap), -0.18, -wrap),
        elbow = {1, -0.43 + level*0.21, 0.02},
    }, Hands.soft, lift)
end

return function(a, b, t, duration, gap)
    local distance = max(0, 0.5*(gap - 0.438 - 0.42*(a.m.belly+b.m.belly)))
    local lift = Pose.pulse(t, 0.06, 0.58, 2.92, 3.32)
    local close = Pose.pulse(t, 0.33, 1.12, 2.33, 2.98)
    local wrap = Pose.pulse(t, 0.50, 1.08, 2.38, 2.84)
    local squeeze = Pose.pulse(t, 1.12, 1.40, 2.10, 2.32)*(0.84+0.16*sin(t*9))
    lean(a, b, t, duration, distance, close)
    lean(b, a, t, duration, distance, close)
    local function arms(left, right)
        embrace(left, right, left.m.arms.left, lift, wrap, close, squeeze)
        embrace(left, right, left.m.arms.right, lift, wrap, close, squeeze)
    end
    arms(a, b)
    arms(b, a)
end
