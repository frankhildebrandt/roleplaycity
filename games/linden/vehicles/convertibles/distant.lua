local Panels = require("games.linden.vehicles.convertibles.panels")
local quad = require("games.linden.vehicles.surfaces").quad
local trim = 0x26333b

local function deck(g, w, a, y, b, h, color)
    quad(g, {-w,y,a}, {-w,h,b}, {w,h,b}, {w,y,a}, color)
end

local function arches(g, s, w, y, top, paint)
    for sign = -1, 1, 2 do
        local z = sign*s.axle
        for endSign = -1, 1, 2 do
            local edge = z+endSign*(s.radius+0.09)
            local a, b = 0.59, w
            if endSign == -1 then a, b = b, a end
            Panels.quad(g, {a,y,edge}, {a,top,edge}, {b,top,edge}, {b,y,edge}, trim)
            local p, q = {w,top-0.189,edge}, {w,top,edge}
            if endSign == 1 then p, q = q, p end
            Panels.triangle(g, p, q, {w,top,edge-endSign*0.21}, paint)
        end
    end
end

local function corner(g, model, sign, height, paint)
    local s, rows = model.spec, model.sections
    local i = sign < 0 and 1 or #rows
    local function rib(w, h, z)
        return {{w,model.floor,z}, {w,h,z}, {0,h,z}}
    end
    local mid = rows[i-sign]
    local a = rib(0.737, rows[i][6], rows[i][1])
    local b = rib(mid[2], mid[6], mid[1])
    local c = rib(s.stripeX, height, sign*(s.axle+s.radius+0.09))
    if sign > 0 then a, c = c, a end
    Panels.join(g, a, b, paint)
    Panels.join(g, b, c, paint)
end

-- A single dark core closes the gaps around all four tyres at long range.
local function shell(g, model, paint)
    local s, y = model.spec, model.floor
    local w, f, b = s.stripeX, model.screenZ, -model.screenZ
    local endZ, top = s.axle+s.radius+0.09, 2*s.radius+0.046
    local front, back = model.sections[1][6], model.sections[#model.sections][6]
    local h, d = model.screenY, model.deck
    g:box(0,(y+top)/2,0, 1.18,top-y,2*endZ,trim)
    arches(g, s, w, y, top, paint)
    corner(g, model, -1, h-0.085, paint)
    Panels.quad(g, {w,top,-endZ}, {w,h-0.085,-endZ}, {w,h,f}, {w,top,f}, paint)
    Panels.quad(g, {w,y,f}, {w,h,f}, {w,d,b}, {w,y,b}, paint)
    Panels.quad(g, {w,top,b}, {w,d,b}, {w,d,endZ}, {w,top,endZ}, paint)
    corner(g, model, 1, d, paint)
    deck(g, w, -endZ,h-0.085, f,h,paint)
    deck(g, w, f,h, f+0.167,h-0.023,trim)
    deck(g, w, f+0.167,h-0.023, model.shelf,d,trim)
    deck(g, w, model.shelf,d, endZ,d,paint)
    deck(g, 0.737, s.frontZ,y, s.frontZ,front,paint)
    deck(g, 0.737, s.rearZ,back, s.rearZ,y,paint)
end

local function lamp(g, x, y, z, color)
    local w = z < 0 and -0.126 or 0.105
    Panels.quad(g, {x-w,y-0.056,z}, {x+w,y-0.056,z}, {x+w,y+0.056,z}, {x-w,y+0.056,z}, color)
end

return function(g, model, paint)
    local s = model.spec
    shell(g, model, paint)
    if model.sport then Panels.face(g, s.frontZ-0.006, {0,0.17, 0.464,0.17, 0.374,0.309, 0,0.309}, trim)
    else Panels.face(g, s.frontZ-0.006, {0,0.512, 0.264,0.512, 0.377,0.688, 0,0.699}, trim) end
    lamp(g, s.lightX, s.lightY, s.lightZ, 0xd8e6e3)
    lamp(g, s.tailX, s.tailY, s.tailZ, 0xda3930)
    local y, z, top, endZ = model.screenY, model.screenZ, s.height-0.09, model.header
    g:box(0,top+0.011,endZ, 1.42,0.071,0.061,paint)
    for sign = -1, 1, 2 do
        g:tube(sign*0.761,y-0.017,z, sign*0.674,top,endZ, 0.061,0.048,3,paint)
        g:box(sign*s.seatX,s.seatY+1.052,s.seatZ+0.163, 0.421,0.471,0.161,model.sport and trim or 0x9d5534)
        g:box(sign*0.906,y+0.047,z+0.17, 0.281,0.115,0.1,paint)
    end
end
