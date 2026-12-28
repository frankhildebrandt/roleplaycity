local Panels = require("games.linden.vehicles.convertibles.panels")
local nickel = 0xc4c6b7

-- A receding centre pad between the two swept bolsters of each seat.
local function backrest(g, model, leather, fabric, accent)
    local s = model.spec
    local x = -s.seatX
    local function rib(h, w, head)
        local y, z = s.seatY+h, s.seatZ+0.078+(h-0.45)*0.12
        local pad, lift = w-(head and 0.051 or 0.091), head and 0.013 or 0.057
        return {
            {x-w,y,z+0.102}, {x-w,y,z+0.02}, {x-w+0.034,y,z-lift},
            {x-pad,y,z}, {x+pad,y,z}, {x+w-0.034,y,z-lift},
            {x+w,y,z+0.02}, {x+w,y,z+0.102},
        }
    end
    local function cover(a, b)
        for i = 1, #a do
            local j = i%#a+1
            Panels.quad(g, a[i], b[i], b[j], a[j], i == 4 and fabric or leather)
        end
    end
    local function top(r)
        Panels.quad(g, r[1], r[8], r[5], r[4], leather)
        Panels.quad(g, r[1], r[4], r[3], r[2], leather)
        Panels.quad(g, r[8], r[7], r[6], r[5], leather)
    end
    local base, shoulder = rib(0.427, 0.26), rib(0.974, 0.274)
    local high = rib(1.09, model.sport and 0.19 or 0.241)
    cover(base, shoulder)
    cover(shoulder, high)
    local neck = rib(1.141, 0.179, true)
    if model.sport then
        cover(high, neck)
    else
        top(high)
        for side = -1, 1, 2 do
            for pole = -1, 1, 2 do
                g:box(side*x+pole*0.089,s.seatY+1.116,s.seatZ+0.206, 0.024,0.07,0.022,nickel)
            end
        end
    end
    local upper = rib(1.263, 0.173, true)
    local round = rib(1.291, 0.162, true)
    local crown = rib(1.302, 0.136, true)
    cover(neck, upper)
    cover(upper, round)
    cover(round, crown)
    top(crown)
    for i = 1, 5 do
        local h = 0.545+i*0.078
        local z, y = s.seatZ+0.075+(h-0.45)*0.12, s.seatY+h
        Panels.quad(g, {x-0.15,y,z}, {x-0.15,y+0.009,z}, {x+0.15,y+0.009,z}, {x+0.15,y,z}, leather)
    end
    local y, z = s.seatY+1.227, s.seatZ+0.167
    Panels.quad(g, {x-0.062,y,z}, {x,y+0.016,z}, {x+0.062,y,z}, {x,y-0.021,z}, accent)
    Panels.quad(g, {x-0.163,y-0.471,z+0.055}, {x+0.163,y-0.471,z+0.055},
                   {x+0.163,y-0.307,z+0.072}, {x-0.163,y-0.307,z+0.072}, fabric)
end

return function(g, model, level, accent)
    local s = model.spec
    local leather = model.sport and 0x222d37 or 0x9d5534
    local fabric = model.sport and 0x4b5355 or 0xe7b57b
    if level == 0 then backrest(g, model, leather, fabric, accent) end
    for sign = -1, 1, 2 do
        local x, y, z = sign*s.seatX, s.seatY, s.seatZ
        if level == 0 then
            g:box(x,y+0.351,z-0.113, 0.519,0.211,0.505,leather)
            g:box(x,y+0.444,z-0.118, 0.367,0.054,0.452,fabric)
            for side = -1, 1, 2 do
                g:box(x+side*0.179,y+0.741,z+0.095, 0.013,0.489,0.018,accent,0,0.12)
            end
        else
            g:box(x,y+0.795,z+0.171, 0.509,0.677,0.138,leather,0,0.12)
            g:box(x,y+1.21,z+0.221, 0.337,0.195,0.132,leather,0,0.11)
        end
    end
end
