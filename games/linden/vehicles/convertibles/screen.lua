local Panels = require("games.linden.vehicles.convertibles.panels")
local Glass = require("games.linden.vehicles.glass")
local profiles = require("games.linden.vehicles.convertibles.profiles")
local seal, mirror, nickel = 0x18272f, 0x99b9c3, 0xd5d9cd

local function glass(g, model, level, paint)
    local y, z, top, endZ = model.screenY, model.screenZ, model.spec.height-0.09, model.header
    local frame = model.sport and paint or nickel
    Glass.across(g, true, {0.768,y,z}, {0.675,top,endZ})
    for sign = -1, 1, 2 do
        local x, upper = sign*0.768, sign*0.675
        g:tube(x,y,z, upper,top+0.013,endZ, 0.049,0.038,level == 0 and 10 or 5,frame)
        if level == 0 then
            g:tube(x*0.946,y,z, upper*0.951,top,endZ, 0.025,0.019,5,seal)
            g:tube(sign*0.285,y+0.026,z, sign*0.384,y+0.068,z+0.019, 0.011,0.009,4,seal)
            g:box(sign*0.337,y+0.062,z+0.017, 0.538,0.014,0.019,seal,0,0,0.042)
        end
    end
    if level ~= 0 then return g:box(0,top+0.012,endZ-0.01, 1.388,0.068,0.068,frame) end
    Panels.header(g, 0.676,top+0.024,endZ-0.01, 0.037,0.038,frame)
    g:box(0,top-0.028,endZ-0.019, 1.333,0.031,0.04,seal,0,-0.36)
    g:box(0,top-0.047,endZ+0.029, 0.027,0.091,0.029,seal)
    g:box(0,top-0.096,endZ+0.037, 0.259,0.078,0.03,seal)
    g:box(0,top-0.096,endZ+0.054, 0.231,0.058,0.009,mirror)
end

local function mirrors(g, model, level, paint)
    local z = model.screenZ+0.162
    for sign = -1, 1, 2 do
        local x, y = sign*(model.spec.halfWidth-0.105), model.screenY+0.121
        if level == 0 then
            g:tube(sign*0.803,y-0.119,z, sign*0.926,y-0.014,z, 0.028,0.022,5,seal)
            g:oval(x,y,z-0.013, 0.105,0.061,0.064,12,paint)
            g:box(x,y,z+0.043, 0.176,0.092,0.037,seal,-sign*0.17)
            g:box(x-sign*0.004,y,z+0.063, 0.157,0.075,0.012,mirror,-sign*0.17)
        else
            g:box(sign*0.912,y-0.052,z, 0.257,0.121,0.104,paint,0,0,sign*0.213)
        end
    end
end

local function door(g, model, side)
    local s = model.spec
    local x = side*(s.stripeX+0.001)
    local z0 = s.stripeZ-s.stripeLength/2-0.021
    local z1 = s.stripeZ+s.stripeLength/2+0.021
    local y = model.sport and 0.664 or 0.685
    g:box(x,0.511,z0, 0.003,0.396,0.009,seal)
    g:box(x,0.543,z1, 0.003,0.46,0.009,seal)
    g:box(x,0.32,(z1+z0)/2, 0.003,0.008,z1-z0,seal)
    g:box(x,y,z1-0.153, 0.016,0.046,0.174,seal)
    g:box(x+side*0.014,y+0.008,z1-0.153, 0.02,0.021,0.139,nickel)
end

-- Follow the waistline all the way round the open front seats.
return function(g, model, level, paint)
    glass(g, model, level, paint)
    mirrors(g, model, level, paint)
    local last
    for _, row in ipairs(profiles(model, level)) do
        if row[1] >= model.screenZ and row[1] <= model.shelf then
            local z, y = row[1], row[5]+0.007
            local edge = {{0.751,y,z},{0.715,y,z},{0.715,model.floor,z}}
            if last then Panels.join(g, last, edge, seal) end
            last = edge
        end
    end
    if level == 0 then
        for side = -1, 1, 2 do door(g, model, side) end
    end
end
