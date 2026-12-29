local dark, edge, metal = 0x222d33, 0x38474d, 0xb8c1be

-- Wrap the back and the two bolsters around a recessed central pad.
local function seats(p)
    local s, g = p.spec, p.g
    local x, y, z = -s.seatX, s.seatY, s.seatZ
    local function section(height, w)
        local h, d = height+y, z+0.096+0.121*(height-0.45)
        local a = {x-w+0.042,h,d+0.116}
        return {a, {x+w-0.042,h,d+0.116}, {x+w,h,d+0.071}, {x+w-0.009,h,d-0.046},
            {x+w-0.055,h,d-0.046}, {x+w-0.095,h,d}, {x-w+0.095,h,d}, {x-w+0.055,h,d-0.046},
            {x-w+0.009,h,d-0.046}, {x-w,h,d+0.071}, a}
    end
    if p.near then
        local low, mid, high = section(0.437,0.271), section(0.925,0.252), section(1.079,0.204)
        p:join(low,mid,dark)
        p:join(mid,high,dark)
        for i = 2, #high-2 do p:triangle(high[1], high[i], high[i+1], dark) end
        for side = -1, 1, 2 do
            local u = x+side*0.133
            p:quad({u,y+0.492,z+0.078},{u,y+0.996,z+0.138},
                {u+0.009,y+0.996,z+0.138},{u+0.009,y+0.492,z+0.078},s.sport and p.paint or p.accent)
        end
    end
    for side = -1, 1, 2 do
        local u = side*x
        if not p.near then g:box(u,y+0.759,z+0.168, 0.486,0.647,0.159,dark,0,0.12) end
        g:box(u,y+1.183,z+0.233, 0.32,0.191,0.143,dark,0,0.098)
        if p.near then
            g:box(u,y+0.368,z-0.116, 0.523,0.198,0.542,dark)
            g:box(u,y+0.46,z-0.133, 0.351,0.03,0.422,s.upholstery)
            g:box(u,y+0.746,z+0.127, 0.305,0.547,0.031,s.upholstery,0,0.12)
            g:box(u,y+1.189,z+0.165, 0.267,0.119,0.029,s.upholstery,0,0.098)
            g:box(u,y+1.088,z+0.212, 0.193,0.082,0.058,edge)
            g:box(u,y+0.934,z+0.125, 0.164,0.018,0.029,s.sport and p.paint or p.accent,0,0.12)
        end
    end
end

local function dashboard(p, w)
    local g, s = p.g, p.spec
    local x, y, z = s.seatX, s.seatY, s.seatZ
    g:box(0,y+0.814,z-0.783, 2*w,0.229,0.239,dark)
    if not p.near then return end
    local trim = s.sport and p.paint or s.upholstery
    g:box(0,y+0.523,-s.footwell+0.006, 2*w,0.666,0.012,dark)
    g:box(0,y+0.907,z-0.82, 2*w+0.053,0.057,0.274,edge)
    g:box(0,y+0.821,z-0.665, 2*w,0.042,0.032,trim)
    g:box(0,y+0.85,z-0.66, 2*w,0.01,0.025,metal)
    g:box(x,y+1.007,z-0.695, 0.359,0.028,0.119,dark,0,0.056)
    g:tube(x,y+0.854,z-0.689, x,y+0.955,z-0.45, 0.059,0.044,8,dark)
    g:box(0,y+0.811,z-0.649, 0.307,0.215,0.064,0x101f27,0,0.116)
    g:box(0,y+0.846,z-0.621, 0.261,0.104,0.023,0x24414c,0,0.116)
    g:box(0,y+0.85,z-0.603, 0.183,0.006,0.011,0x1880d5c9)
    g:box(0.043,y+0.85,z-0.596, 0.008,0.035,0.006,0x18ffb857)
    for sign = -1, 1, 2 do
        local u = sign*(w-0.081)
        g:box(u,y+0.881,z-0.657, 0.116,0.051,0.034,0x111d22)
        g:box(u,y+0.881,z-0.638, 0.109,0.009,0.011,metal)
        g:tube(sign*0.095,y+0.751,z-0.613, sign*0.095,y+0.751,z-0.587, 0.021,0.019,8,metal)
    end
    g:box(0,y+0.334,z-0.177, 0.205,0.251,0.955,dark)
    g:box(0,y+0.472,z-0.346, 0.15,0.029,0.253,edge)
    g:tube(0,y+0.482,z-0.359, 0,y+0.592,z-0.311, 0.033,0.022,6,metal)
    g:oval(0,y+0.601,z-0.303, 0.042,0.038,0.054,6,dark)
end

return function(p)
    local s, g = p.spec, p.g
    local w, y = s.width-0.142, s.seatY
    local span = s.footwell
    local rear = s.benchZ+0.17
    local width = s.sport and s.track-s.radius or w
    seats(p)
    dashboard(p, w)
    g:box(0,y+0.8,rear, 2*width,0.555,0.163,dark,0,0.15)
    if s.sport then g:box(0,y+0.91,rear+0.016, 2*w,0.328,0.157,dark,0,0.15) end
    g:box(0,y+0.899,(s.screen+rear)/2, 2*w,0.059,s.screen-rear,edge)
    if not p.near then return end
    local low, high = y+0.193, 2*s.radius+0.049
    p:quad({w,low,-span}, {w,low,span}, {w,high,span}, {w,high,-span}, dark)
    local length = s.sport and 0.348 or 0.453
    g:box(0,y+0.426,rear-length/2, 2*width,0.164,length,s.upholstery)
    g:box(0,y+0.791,rear-0.085, 2*width-0.099,0.428,0.031,s.upholstery,0,0.15)
    for side = -1, 1, 2 do
        g:box(side*(s.sport and 0.26 or 0.437),y+1.098,rear+0.015, 0.258,0.137,0.122,dark,0,0.116)
        g:box(side*(w-0.022),y+0.685,0, 0.074,0.063,1.321,s.upholstery)
    end
    local h = s.roofY-0.165
    g:box(0,h+0.054,s.header+0.049, 0.026,0.105,0.022,dark,0,-0.551)
    g:box(0,h,s.header+0.071, 0.243,0.072,0.032,dark)
    g:box(0,h,s.header+0.089, 0.222,0.051,0.006,0x1593acb0)
end
