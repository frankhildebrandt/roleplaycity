-- The arms of somebody who lies in cuffs. Shoulders, elbows and wrists take the turns that police/shackled.lua gives them, so
-- the hands stay together on their side of the body, also while the person gets up into nearly the same turns.
local Cuffs = {}
local acos, max, min, pi, sin = math.acos, math.max, math.min, math.pi, math.sin
local duration, play = 1.2, 0.01 -- seconds to close or open, and radians that closed cuffs leave to every joint

local function turn(key, side)
    return {x = key[2], y = side*key[3], z = side*key[4], w = key[1]}
end

-- Ease the arms into the cuffs or back to their ordinary stops, also of somebody who already lies still.
function Cuffs.follow(rig, shackled, elapsed)
    local cuffs = shackled.cuffs
    if rig.cuffs ~= cuffs then
        rig.cuffs, rig.fastening = cuffs, 0
        for _, b in ipairs(rig.arms) do b.turn = cuffs and turn(shackled.lying[cuffs][b.link], b.side) or nil end
    end
    if not rig.fastening then return end
    rig.fastening = min(1, rig.fastening + elapsed/duration)
    local slack = max(play, pi*(1 - rig.fastening)^2)
    local done = rig.fastening == 1
    if done then rig.fastening = nil end
    for _, b in ipairs(rig.arms) do b.slack = (cuffs or not done) and slack or nil end
    rig.sleeping, rig.quiet = false, 0
end

-- Move a turn towards its goal until the angle between both is no wider than the slack.
function Cuffs.ease(slack, x, y, z, w, gx, gy, gz, gw)
    local dot = x*gx + y*gy + z*gz + w*gw
    local sign = dot < 0 and -1 or 1
    local angle = acos(min(1, sign*dot))
    if angle <= slack/2 then return x, y, z end
    local k, g = sign*sin(slack/2)/sin(angle), sin(angle - slack/2)/sin(angle)
    x, y, z, w = k*x + g*gx, k*y + g*gy, k*z + g*gz, k*w + g*gw
    if w < 0 then return -x, -y, -z end
    return x, y, z
end

return Cuffs
