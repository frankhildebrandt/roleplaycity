local dark, metal = 0x18242b, 0xc3cacc
local Trim = {}

local function mirror(p)
    local s, w = p.spec, p.spec.halfWidth-0.009
    local x, y, z = w-0.089, s.sill+0.105, s.seatZ-0.624
    for side = -1, 1, 2 do
        p.g:tube(side*(s.width-0.1),y-0.106,z-0.058, side*(x-0.016),y-0.013,z,
            0.036,0.023,9,dark)
    end
    local function shape(scale, dz)
        local row = {}
        for _, v in ipairs({{-0.09,-0.047}, {0.052,-0.051}, {0.089,-0.013},
                {0.08,0.033}, {0.038,0.06}, {-0.063,0.059}, {-0.091,0.028}}) do
            row[#row+1] = {x+v[1]*scale, y+v[2]*scale, z+dz+v[1]*0.236}
        end
        row[#row+1] = row[1]
        return row
    end
    local front, rim, glass = shape(0.58,-0.057), shape(1,0.019), shape(0.813,0.036)
    local color = s.sport and p.accent or p.paint
    p:join(front,rim,color)
    p:join(rim,glass,dark)
    for i = 1, #front-1 do
        p:triangle({x,y,z-0.074},front[i+1],front[i],color)
        p:triangle({x,y,z+0.036},glass[i],glass[i+1],0x1598afb2)
    end
end

local function handle(p, z)
    local s = p.spec
    local x, y = s.width+0.006, s.ridge-0.061
    p:quad({x,y-0.025,z-0.089}, {x,y+0.025,z-0.082}, {x,y+0.025,z+0.086}, {x,y-0.025,z+0.061}, dark)
    for sign = -1, 1, 2 do
        p.g:box(sign*(x+0.007),y+0.004,z, 0.022,0.026,0.151,s.sport and p.accent or metal)
    end
end

local function seam(p, from, to)
    local s, x = p.spec, p.spec.width
    local function profile(dz)
        local z = to+dz
        local row = p:shoulder(x+0.003,z,s.ridge,p:waist(z)+0.002,0)
        table.insert(row,1,{x+0.003,s.radius,from+dz})
        return row
    end
    p:join(profile(-0.006),profile(0.006),dark)
end

local function sill(p, span)
    local s, x = p.spec, p.spec.width
    local y, h = s.seatY+0.184, s.radius
    local function profile(z, kick)
        return {{x+0.026,y+0.035+kick,z}, {x+0.011,h-0.017+kick*0.4,z}, {x+0.005,h+0.002,z}}
    end
    local a, b = profile(-span,0), profile(span-0.294,0)
    local c = profile(span,0.036)
    local color = s.estate and dark or p.paint
    p:join(a,b,color)
    p:join(b,c,color)
    local ledge = {x+0.009,y-0.016,span-0.294}
    p:quad({x+0.009,y-0.016,-span},a[1],b[1],ledge,dark)
    p:quad(ledge,b[1],c[1],{x+0.009,y-0.016,span},dark)
    local u = x+0.028
    p:quad({u,y+0.027,-span}, {u,y+0.039,-span}, {u,y+0.046,span-0.315}, {u,y+0.027,span-0.315},p.accent)
    p:quad({u,y+0.027,span-0.315}, {u,y+0.046,span-0.315}, {u,y+0.092,span}, {u,y+0.061,span},p.accent)
end

function Trim.build(p)
    local s = p.spec
    local span = s.axle-s.arch
    if not p.near then
        local x, y, z = s.width-0.085, s.sill, s.seatZ-0.624
        p:quad({x,y,z-0.067}, {x,y+0.039,z-0.041},
            {s.width+0.04,y+0.108,z}, {s.width+0.04,y+0.068,z-0.024}, dark)
        for sign = -1, 1, 2 do
            p.g:box(sign*(s.halfWidth-0.091),y+0.102,z, 0.17,0.107,0.091,dark)
        end
        return
    end
    mirror(p)
    sill(p, span)
    seam(p, -span+0.031, math.max(-span+0.024,s.cowl+0.012))
    seam(p, s.pillar-0.034, s.pillar)
    handle(p, s.pillar-0.135)
    if not s.sport then
        seam(p,span-0.063,span-0.016)
        handle(p,span-0.143)
    end
    for sign = -1, 1, 2 do
        p.g:box(sign*0.337,s.sill+0.045,s.cowl-0.012, 0.528,0.013,0.017,dark,0,0,sign*0.035)
    end
end

-- Keep the optional sill graphics below the independent commercial door lettering.
function Trim.stripe(p, color)
    local s = p.spec
    local x, y, d = s.stripeX+0.005, s.radius+0.011, s.stripeLength/2
    local rise = s.sport and 0.106 or s.estate and 0.057 or 0.025
    local finish = s.sport and d-0.18 or d
    p:quad({x,y,-d}, {x,y+0.024,-d}, {x,y+rise,finish}, {x,y,finish-0.121}, color)
    if s.sport then
        for i = 0, 1 do
            local z = d-0.09*i
            p:quad({x,y,z-0.176}, {x,y+rise,z-0.055}, {x,y+rise,z}, {x,y,z-0.121}, color)
        end
    end
end

return Trim
