local Panels = require("games.linden.vehicles.utility.panels")
local Inserts = require("games.linden.vehicles.utility.inserts")
local dark, slate, metal = 0x141f26, 0x303d43, 0xa2aeac

-- Cabin details face the driver (+Z) even though they are ahead of the front seats.
local function panel(g, s, z, color, x1, y1, x2, y2)
    Panels.side(g, s, {x1,y1,z}, {x2,y1,z}, {x2,y2,z}, {x1,y2,z}, color)
end

local function console(g, y, z, color)
    g:box(0,y+0.791,z-0.633, 0.321,0.213,0.061, dark)
    panel(g, 1, z-0.601, 0x18355561, -0.137,y+0.748, 0.137,y+0.874)
    for i = 0, 3 do
        panel(g, 1, z-0.599, 0x18b6e2d6, -0.116,y+0.77+i*0.026, -0.037+i*0.012,y+0.78+i*0.026)
    end
    for i, level in ipairs({2,4,3,5,2}) do
        local x = 0.015+i*0.019
        panel(g, 1, z-0.599, 0x18efc68c, x,y+0.768, x+0.011,y+0.768+level*0.016)
    end
    for s = -1, 1, 2 do
        g:tube(s*0.113,y+0.713,z-0.607, s*0.113,y+0.713,z-0.58, 0.021,0.018,7,metal)
    end
    g:box(0,y+0.364,z-0.179, 0.221,0.324,0.842, dark)
    g:tube(0,y+0.49,z-0.3, 0,y+0.62,z-0.251, 0.024,0.017,6,metal)
    g:box(0,y+0.628,z-0.246, 0.061,0.06,0.096, color, 0,-0.21)
end

local function mirror(g, y, z)
    g:box(0,y-0.043,z, 0.028,0.107,0.029, dark)
    Inserts.pad(g, 0,y-0.105,z, 0.245,0.079,0.038, dark, 0,0.019,2)
    Inserts.plate(g, 1, 0x1589a6b0, 0,y-0.105,z+0.021, 0.222,0.059,0.013, false)
end

-- The shared cluster ends at z - 0.612. Keep the dash, trim and column behind its two faces. The dash fills the whole
-- width of the cabin and the wall before the feet the space between the wheels.
return function(g, car, level, accent, cowl, roof, header)
    local x,y,z = car.seatX,car.seatY,car.seatZ
    local w = car.coach and 2*car.coach.lining or 1.683
    g:box(0,y+0.789,z-0.796, w,0.257,0.235, slate)
    g:box(0,y+0.882,(cowl+z-0.81)/2, w-0.021,0.122,z-0.79-cowl, dark)
    if level ~= 0 then return end
    g:box(0,y+0.468,z-0.872, car.coach and 2*car.coach.arch.front or 0.828,0.531,0.091, dark)
    g:box(0,y+0.835,z-0.668, w-0.075,0.063,0.038, accent)
    g:box(0,y+0.883,z-0.673, w-0.101,0.008,0.035, metal)
    g:box(x,y+0.943,z-0.756, 0.412,0.155,0.15, dark)
    g:tube(x,y+0.818,z-0.659, x,y+0.955,z-0.45, 0.046,0.04,8,dark)
    for s = -1, 1, 2 do
        g:box(s*(w/2-0.12),y+0.84,z-0.651, 0.101,0.101,0.022, dark)
        for i = -1, 1 do
            panel(g, s, z-0.639, metal, w/2-0.157,y+0.835+i*0.022, w/2-0.082,y+0.841+i*0.022)
        end
        g:box(s*0.211*w,y+0.97,cowl+0.03, 0.344*w,0.016,0.021, dark, 0,0,s*0.031)
        g:box(s*0.121,y+0.941,cowl+0.03, 0.041,0.049,0.032, dark)
    end
    console(g, y, z, accent)
    mirror(g, roof, header)
end
