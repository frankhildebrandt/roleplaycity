local sin, cos, max = math.sin, math.cos, math.max

-- A pedal and a peg support the ball of the foot. A floorboard supports the whole shoe.
local function support(spec, crank, sign, height)
    if spec.category == "Fahrrad" then
        local radius = sign*spec.crankRadius
        local y = spec.crankY + radius*cos(crank) + 0.012
        local z = spec.crankZ + radius*sin(crank)
        local down = (1 - sign*cos(crank))/2
        local lift = 0.11 + max(0, 1.59 - height)*1.65
        return spec.pedalX, y, z, -lift*down, 0.10
    elseif spec.category == "Motorrad" then
        return 0.245, 0.345, 0.155, -0.26, 0.29
    elseif spec.category == "Motorroller" then
        return 0.135, 0.245, -0.21, 0, 0.14, true
    end
    return 0.035, spec.seatY, sign*0.145, 0, 0.12, true
end

-- Blend from the last standing footprint, bypassing the chair pose during boarding.
local function plant(gait, foot, t, x, y, z, pitch, knee, bend)
    local a = foot.ankle
    if t < 1 then foot:roll(gait.now, gait.scale) end
    local keep = 1 - t
    a.x, a.y, a.z = keep*a.x + t*x, keep*a.y + t*y, keep*a.z + t*z
    a.knee, a.pitch = keep*a.knee - t*foot.sign*knee, keep*a.pitch + t*pitch
    a.yaw, a.free, a.bend = keep*a.yaw, keep*a.free, keep*a.bend + t*bend
end

-- Work back from the contact patch. A flat pedal can only use the toe flexion left by the shoe.
return function(motion, spec, crank, offset, seat)
    local gait, scale = motion.gait, motion.scale
    for i, foot in ipairs(gait.feet) do
        local leg, sign = gait.legs[i], foot.sign
        local x, y, z, pitch, knee, flat = support(spec, crank, sign, motion.height)
        local across = motion.pose:pivot(leg.ball) - motion.pose:pivot(leg.foot)
        local front = foot.front
        if flat then
            across = across/2
            front = (front + foot.sole.tip - foot.sole.heel)/2
        end
        local pivot = spec.category == "Fahrrad" and foot.ball or 0
        if pivot > 0 then pitch = max(pitch, -foot.flexion) end
        local c, s = cos(pitch), sin(pitch)
        local up = y/scale + pivot + (foot.height-pivot)*c - front*s
        local back = (z-seat)/scale + (foot.height-pivot)*s + front*c
        plant(gait, foot, motion.seated, sign*x/scale - across, up, back, pitch, knee, pivot > 0 and -pitch or 0)
        leg:solve(foot.ankle, gait.pelvis, gait.inverse, offset/scale)
    end
end
