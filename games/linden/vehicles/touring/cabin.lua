local Glass = require("games.linden.vehicles.glass")
local seal, lining = 0x182329, 0x42494b

-- Vary the crown and taper down to the front and rear headers. Leave a flat pad at the summit.
local function roof(p, color)
    local s, last, ceiling = p.spec
    local x = s.width-(s.estate and 0.151 or 0.186)
    local function row(z, drop, inset, cap)
        local y, w = s.roofY-drop, x-inset
        local edge = {w-0.017,y-0.071,z}
        local profile = {edge, {w,y-0.047,z}, {w-0.062,y-0.013,z}, {0.307,y,z}, {0,y,z}}
        if p.near then
            profile = {edge, {w-0.003,y-0.061,z}, {w,y-0.047,z}, {w-0.008,y-0.033,z},
                       {w-0.032,y-0.021,z}, {w-0.117,y-0.008,z}, {0.307,y,z}, {0,y,z}}
        end
        local bottom = {{0,y-0.035,z}, edge}
        if last then
            p:join(last, profile, color)
            p:join(ceiling, bottom, lining)
            if p.near then
                local a, b = last[1], profile[1]
                local c, d = {b[1]+0.004,b[2]-0.019,z}, {a[1]+0.004,a[2]-0.019,a[3]}
                p:quad(d,a,b,c,s.sport and seal or p.accent)
            end
        end
        if cap then
            for i = 1, #profile-1 do
                local a, b = profile[i], profile[i+1]
                if not last then a, b = b, a end
                p:triangle(bottom[1], a, b, seal)
            end
        end
        last, ceiling = profile, bottom
        return edge
    end
    local rearDrop = s.estate and 0.033 or s.sport and 0.065 or 0.105
    local steps = p.near and 5 or 2
    local front = row(s.header, 0.062, 0.039, true)
    for i = steps-1, 1, -1 do
        local t = i/steps
        row(s.roofZ+(s.header-s.roofZ)*t, 0.062*t^3, 0.039*t^3)
    end
    row(s.roofZ, 0, 0)
    for i = 1, steps-1 do
        local t = i/steps
        row(s.roofZ+(s.hatch-s.roofZ)*t, rearDrop*t^2.7, 0.042*t^3)
    end
    local rear = row(s.hatch, rearDrop, 0.042, true)
    return front, rear, x
end

-- The outer edge follows the roof even where it drops into the rear glass.
local function post(p, a, b, c, d, color)
    local function inside(v) return {v[1]-0.055,v[2],v[3]} end
    local e, f, g, h = inside(a), inside(b), inside(c), inside(d)
    p:quad(a,b,c,d,color)
    p:quad(e,f,b,a,color)
    p:quad(d,c,g,h,seal)
    p:quad(e,h,g,f,seal)
end

local function door(p, z)
    local s, x = p.spec, p.spec.width-0.08
    local y = p:waist(z)
    return {{x,y-0.004,z}, {x+0.003,y+0.021,z}, {x-0.058,y+0.022,z}, {x-0.063,2*s.radius+0.048,z}}
end

-- Follow the pillars along the side. The rear ends of the panes lie behind the next pillar.
local function glaze(p, pillars)
    for i = 2, #pillars do
        local a, b = pillars[i-1], pillars[i]
        for sign = -1, 1, 2 do Glass.side(p.g, sign, a[1], a[2], b[2], b[1]) end
    end
end

local function rack(p)
    local y = p.spec.roofY
    local function section(z, h)
        local a = {0.648,h-0.024,z}
        return {a, {0.648,h+0.021,z}, {0.594,h+0.021,z}, {0.594,h-0.024,z}, a}
    end
    local a, b = section(-0.198,y+0.041), section(1.667,y+0.041)
    p:join(section(-0.354,y-0.057),a,seal)
    p:join(a,b,p.accent)
    p:join(b,section(1.858,y-0.045),seal)
    if not p.near then return end
    for sign = -1, 1, 2 do p.g:box(sign*0.621,y+0.008,0.724, 0.052,0.047,0.087,seal) end
end

local function spoiler(p, rear)
    local s = p.spec
    local w, z, y = rear[1]+0.078, s.hatch+0.057, rear[2]+0.056
    p.g:box(0,y,z, 2*w,0.049,0.213,p.accent,0,-0.065)
    p.g:box(0,y-0.033,z+0.081, 0.417,0.025,0.043,0xbf2228)
end

return function(p)
    local s = p.spec
    local front, rear, x = roof(p, s.sport and p.accent or p.paint)
    local w = s.width-0.08
    local first, last = door(p,s.cowl), door(p,s.screen)
    p:quad(first[1], first[2], last[2], last[1], s.sport and p.accent or 0xb9c6c6)
    p:quad(first[2], first[3], last[3], last[2], seal)
    p:quad(first[3], first[4], last[4], last[3], seal)
    local a = {x-0.033,front[2]+0.033,s.header+0.117}
    local b = {w,s.sill+0.006,s.cowl+0.123}
    post(p, {w,s.sill-0.005,s.cowl}, front, a, b, p.paint)
    local y = p:waist(s.pillar)
    local pillars = {{b, a}, {{w-0.01,y,s.pillar}, {x-0.025,s.roofY-0.047,s.pillar+0.045}}}
    post(p, {w,y,s.pillar-0.053}, {x-0.015,s.roofY-0.047,s.pillar},
         {x-0.015,s.roofY-0.047,s.pillar+0.091}, {w,y,s.pillar+0.053}, seal)
    local rearTop = s.hatch-(s.estate and 0.183 or 0.309)
    local c = {w,p:waist(s.quarter),s.quarter}
    local d = {x-0.029,s.roofY-0.071,rearTop}
    post(p, c,d,rear,{w,s.waist,s.screen},p.paint)
    if s.estate then
        post(p, {w,p:waist(1.212),1.212}, {x-0.02,s.roofY-0.061,1.156},
             {x-0.02,s.roofY-0.061,1.236}, {w,p:waist(1.301),1.301}, seal)
        pillars[3] = {{w-0.01,p:waist(1.257),1.257}, {x-0.03,s.roofY-0.061,1.196}}
        rack(p)
    elseif s.sport then
        spoiler(p, rear)
    end
    pillars[#pillars+1] = {c, d}
    glaze(p, pillars)
    Glass.across(p.g, true, {w-0.02,s.sill-0.005,s.cowl}, {front[1]-0.02,front[2],s.header})
    Glass.across(p.g, false, {w-0.02,s.waist,s.screen}, {rear[1]-0.02,rear[2],s.hatch})
    p.g:box(0,s.sill+0.012,s.cowl+0.01, 2*w-0.018,0.039,0.085,seal)
    p.g:box(0,s.waist+0.012,s.screen-0.03, 2*w-0.018,0.039,0.093,seal)
    if not p.near then return end
    p:quad(b,a,{a[1],a[2],a[3]+0.034},{w,b[2],b[3]+0.032},seal)
    p.g:box(0,front[2]+0.012,s.header, 2*front[1],0.069,0.029,0x354953,0,0.705)
    p.g:box(0,rear[2]+0.016,s.hatch, 2*rear[1],0.068,0.047,0x354953,0,-0.61)
end
