local seats = require("games.linden.vehicles.convertibles.seats")
local screen = require("games.linden.vehicles.convertibles.screen")
local quad = require("games.linden.vehicles.surfaces").quad
local trim, dark, nickel = 0x303940, 0x19262c, 0xc4c6b7

local function radio(g, y, z, sport)
    g:box(0,y+0.79,z-0.615, 0.276,0.16,0.064,dark)
    g:box(0,y+0.824,z-0.58, 0.241,0.06,0.013,0x327478)
    local function mark(x, v, w, h, color, lift)
        local b, f = y+v, z-0.572+(lift or 0)
        quad(g, {x,b,f}, {x+w,b,f}, {x+w,b+h,f}, {x,b+h,f}, color)
    end
    if sport then
        for i, h in ipairs({12,18,26,34,21,15,28,21,14}) do
            mark(-0.109+i*0.02,0.804,0.014,h/1000,0x18b6e2ca)
        end
    else
        mark(-0.108,0.811,0.216,0.004,nickel)
        for i = -4, 4 do
            mark(i*0.024,0.825,0.003,i%2 == 0 and 0.016 or 0.01,nickel)
        end
        mark(0.031,0.803,0.006,0.041,0xe68c47,0.001)
    end
    for i = -1, 1 do
        g:box(i*0.032,y+0.751,z-0.58, 0.023,0.019,0.014,i == 0 and 0xc04735 or trim)
    end
end

local function controls(g, model, inlay)
    local s, y, z = model.spec, model.spec.seatY, model.spec.seatZ
    g:tube(s.seatX,y+0.862,z-0.666, s.seatX,y+0.955,z-0.45, 0.058,0.045,8,dark)
    radio(g, y, z, model.sport)
    for side = -1, 1, 2 do
        local x = side*0.607
        g:box(x,y+0.848,z-0.623, 0.127,0.074,0.03,dark)
        for i = -1, 1 do
            g:box(x,y+0.848+i*0.018,z-0.605, 0.108,0.006,0.011,nickel)
        end
        g:tube(side*0.091,y+0.754,z-0.586, side*0.091,y+0.754,z-0.558, 0.021,0.018,7,nickel)
        g:box(side*0.695,y+0.691,z-0.158, 0.058,0.05,0.469,inlay)
        g:box(side*0.703,y+0.782,z-0.226, 0.026,0.032,0.137,nickel)
        g:box(s.seatX+side*0.085,y+0.264,z-0.707, 0.079,0.118,0.021,nickel,0,-0.36)
        g:box(side*0.118,y+0.452,z, 0.038,0.117,0.068,dark,0,0.17)
        g:box(side*0.118,y+0.508,z+0.013, 0.029,0.014,0.045,0xcb4f35,0,0.17)
    end
    g:box(0,y+0.34,z-0.133, 0.186,0.281,0.963,trim)
    g:box(0,y+0.487,z-0.324, 0.145,0.016,0.321,inlay)
    g:box(0,y+0.502,z+0.097, 0.179,0.078,0.366,dark)
    g:tube(0,y+0.476,z-0.352, 0,y+0.609,z-0.3, 0.022,0.015,6,nickel)
    g:oval(0,y+0.618,z-0.3, 0.043,0.045,0.048,8,dark)
end

return function(g, model, level, paint, accent)
    local s = model.spec
    local y, z, back = s.seatY, s.seatZ, model.shelf
    local inlay = model.sport and paint or 0xb27345
    screen(g, model, level, paint)
    seats(g, model, level, accent)
    g:box(0,model.deck/2+0.086,back+0.015, 1.49,model.deck-0.16,0.039,dark)
    g:box(0,y+0.531,model.screenZ, 1.495,0.678,0.061,dark)
    g:box(0,y+0.792,(model.screenZ+z-0.65)/2, 1.49,0.238,z-0.65-model.screenZ,trim)
    g:box(0,model.screenY-0.014,model.screenZ, 1.498,0.056,0.086,dark)
    if level == 0 then
        g:box(0,y+0.823,z-0.646, 1.433,0.059,0.029,inlay)
        g:box(0,y+0.781,z-0.635, 1.416,0.013,0.017,nickel)
        controls(g, model, inlay)
    end
end
