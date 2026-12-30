local arch = require("games.linden.vehicles.touring.arch")
local dark, liner = 0x243037, 0x141d23

local function rocker(s, x, z, y, offset)
    local low = s.seatY+0.16
    return {{x-0.042,low,z-0.083*offset}, {x+0.005,low+0.045,z-0.024*offset},
            {x,s.radius,z}, {x,y,z-0.019*offset}}
end

-- Fold the bonnet beside the fenders and flatten its leading edge against the nose.
local function deck(x, z, height, rise, near, crease)
    local edge, middle = {x-0.08,height,z}, {0,height+rise,z}
    if not near then return {edge, middle} end
    local u, y = x*0.767, height+rise*1.04
    local rib = {x*0.65,height+rise*0.22,z}
    if not crease then return {edge, {u,y,z}, rib, middle} end
    return {edge, {u+0.013,y,z}, {u+0.005,y-crease,z}, {u-0.005,y-crease,z},
            {u-0.013,y,z}, rib, middle}
end

local function center(row)
    local result = {}
    for i, point in ipairs(row) do result[i] = {0,point[2],point[3]} end
    return result
end

-- Sweep the same cross-sections around the bumper corners, stopping at the wheel and glass.
local function endPanels(p, sign)
    local s, front = p.spec, sign < 0
    local edge = (front and s.frontZ or s.rearZ)-sign*0.012
    local root = s.ridge + (front and -0.052 or 0.024)
    local endY = front and s.ridge+(s.estate and 0.047 or 0.012) or s.waist-0.059
    local glass = front and s.sill or s.waist
    local w, a = s.width, s.axle+s.arch
    local screen = front and s.cowl or s.screen
    local length = math.abs(edge-screen)-0.074
    local last, belt, hood
    local function join(a, b)
        if front then p:join(a,b,p.paint) else p:join(b,a,p.paint) end
    end
    local function station(z, x, base, offset, solid)
        local d = z-offset*0.074
        local t = math.max(0, 1-math.abs(d-screen)/length)
        local lift = front and t*(1.73-0.73*t) or 1-(1-t)^3
        local height = endY+(glass-endY)*lift
        local rise = 0.013*t+(front and 0.022 or 0.01)*math.sin(t*math.pi)
        local high = p:shoulder(x, z, base, height, offset)
        local crease = (front or not (s.sport or s.estate)) and math.min(t*0.21,0.008)
        local top = deck(x, d, height, rise, p.near, crease)
        if solid then
            local low = rocker(s, x, z, base, offset)
            join(last or center(low), low)
            last = low
        end
        join(belt or center(high), high)
        if hood then join(hood, top) end
        belt, hood = high, top
    end
    local steps = p.near and 7 or 2
    local radius = s.estate and 0.145 or 0.181
    for i = 0, steps do
        local angle = i*math.pi/(2*steps)
        local bend = math.cos(angle)
        local z = edge-sign*math.min(0.197,length+0.047)*(1-bend)
        local x = w-radius+(radius-0.006)*math.sin(angle)
        station(z, x, s.ridge+(root-s.ridge)*bend, sign*bend, true)
    end
    if screen > a then
        station(screen,w,s.ridge,0,true)
        join(last, rocker(s,w,a,s.ridge,0))
    else
        station(sign*a,w,s.ridge,0,true)
        if front and p.near then
            station(-s.axle-0.223,w,s.ridge,0)
            station(-s.axle,w,s.ridge,0)
        end
        station(screen,w,s.ridge,0)
    end
    return belt
end

return function(p)
    local s = p.spec
    local front, rear = endPanels(p, -1), endPanels(p, 1)
    p:join(front, rear, p.paint)
    local span = s.axle-s.arch
    p:join(rocker(s,s.width,-span,s.ridge,0), rocker(s,s.width,span,s.ridge,0), p.paint)
    arch(p, -s.axle)
    arch(p, s.axle)
    -- Fit the two footwells beside the central pan so the underside has a single skin.
    local inner, outer = s.track-s.radius, s.width-0.04
    p.g:box(0,s.seatY+0.183,0, 2*inner,0.047,2*(s.rearZ-0.08),liner)
    for side = -1, 1, 2 do
        p.g:box(side*(inner+outer)/2,s.floorY-0.035/2,0, outer-inner,0.035,2*s.footwell,dark)
    end
end
