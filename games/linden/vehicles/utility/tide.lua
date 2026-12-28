local Panels = require("games.linden.vehicles.utility.panels")
local Inserts = require("games.linden.vehicles.utility.inserts")
local bar, face = Panels.bar, Panels.face
local rubber, slate, silver = 0x162632, 0x465864, 0xb8c7c5
local lens, amber, red = 0xe7f5f8, 0xf19c39, 0xd3343c

-- Two low crests mark the island coachbuilder on the bonnet and the cargo door.
local function wave(g, z, y, color)
    face(g,1,z, color, -0.085,y, -0.031,y+0.021, -0.031,y+0.045, -0.085,y+0.024)
    face(g,1,z, color, -0.031,y+0.021, 0.031,y-0.005, 0.031,y+0.019, -0.031,y+0.045)
    face(g,1,z, color, 0.031,y-0.005, 0.085,y+0.02, 0.085,y+0.044, 0.031,y+0.019)
end

local function nose(g, car, s)
    local f = car.lightZ
    face(g,s,f+0.008, slate, 0,0.56, 0.36,0.579, 0.374,0.599, 0,0.578)
    bar(g,s,f, amber, 0.73,0.672, 0.795,0.714)
    local z = car.frontZ-0.002
    face(g,s,z, rubber, 0.384,0.294, 0.661,0.295, 0.796,0.425, 0.677,0.425)
    face(g,s,z-0.003, silver, 0.528,0.319, 0.666,0.335, 0.692,0.365, 0.635,0.365)
end

-- Wrap the rear signal around the upper corners of the tailgate.
local function upright(g, s, color, x1, x2, offset)
    Panels.side(g, s, {x1,1.04,2.273+offset}, {x2,1.04,2.273+offset},
                {x2-0.05,1.622,2.136+offset}, {x1-0.05,1.622,2.136+offset}, color)
end

local function tail(g, car, s)
    local z = car.tailZ
    bar(g,s,z, amber, 0.754,0.632, 0.795,0.69)
    bar(g,s,z, lens, 0.623,0.632, 0.742,0.69)
    face(g,s,z, red, 0.575,0.776, 0.795,0.775, 0.796,0.815, 0.497,0.815)
    bar(g,s,car.rearZ+0.002, red, 0.606,0.347, 0.789,0.379)
    bar(g,s,car.bodyZ+0.003, rubber, 0.538,0.523, 0.549,0.771)
end

return function(g, car, level, accent)
    local f, z = car.lightZ, car.tailZ
    for s = -1, 1, 2 do
        local x,y = car.lightX,car.lightY
        face(g,s,f+0.009, rubber, 0,0.533, 0.354,0.536, 0.476,0.683, 0,0.653)
        face(g,s,f+0.016, rubber, 0.419,0.677, 0.781,0.617, 0.821,0.822, 0.466,0.742)
        Inserts.lens(g, s, level, lens, x,y,f, 0.218,0.066,0.022)
        x,y = car.tailX,car.tailY
        Inserts.lens(g, s, level, rubber, 0.6815,0.716,z-0.018, 0.261,0.208,0.026)
        Inserts.lens(g, s, level, red, x,y,z, 0.214,0.07,0.023)
        if level ~= 2 then
            Panels.corner(g, car, level, s, -1, lens, 0.79,0.818,0.193)
            Panels.corner(g, car, level, s, 1, red, 0.796,0.791,0.111)
            upright(g, s, rubber, 0.758,0.874,0)
            upright(g, s, red, 0.777,0.853,0.004)
            face(g,s,f+0.008, silver, 0,0.612, 0.428,0.655, 0.451,0.68, 0,0.637)
            face(g,s,f+0.004, lens, 0.431,0.685, 0.811,0.774, 0.826,0.808, 0.448,0.719)
            bar(g,s,z, silver, 0.0,0.765, 0.521,0.78)
        end
        if level == 0 then
            nose(g, car, s)
            tail(g, car, s)
        end
    end
    if level ~= 0 then return end
    wave(g, f, 0.696, accent)
    wave(g, f, 0.744, silver)
    wave(g, z, 0.694, accent)
    g:box(0,0.864,2.388, 0.397,0.037,0.046, rubber)
    g:box(0,1.663,2.14, 0.492,0.035,0.035, red)
end
